package com.wens.service;

import com.wens.dto.ReportDtos.*;
import com.wens.entity.DoseLog;
import com.wens.entity.DoseStatus;
import com.wens.entity.Medication;
import com.wens.entity.PatientProfile;
import com.wens.entity.Schedule;
import com.wens.exception.ApiException;
import com.wens.repository.DoseLogRepository;
import com.wens.repository.MedicationRepository;
import com.wens.repository.ScheduleRepository;
import com.wens.security.AuthUser;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** FR-28 to FR-30: how well the patient followed the medication plan. */
@Service
@Transactional(readOnly = true)
public class ReportService {

    public static final int MAX_DAYS = 92;

    private final AccessService access;
    private final DoseLogRepository doses;
    private final ScheduleRepository schedules;
    private final MedicationRepository medications;
    private final Clock clock;

    public ReportService(AccessService access, DoseLogRepository doses, ScheduleRepository schedules,
                         MedicationRepository medications, Clock clock) {
        this.access = access;
        this.doses = doses;
        this.schedules = schedules;
        this.medications = medications;
        this.clock = clock;
    }

    /** [from, to] inclusive. */
    public AdherenceReport adherence(AuthUser caregiver, Long patientId, LocalDate from, LocalDate to) {
        PatientProfile patient = access.requireCaregiver(caregiver, patientId);
        if (to.isBefore(from)) {
            throw ApiException.badRequest("'to' must not be before 'from'");
        }
        if (from.plusDays(MAX_DAYS).isBefore(to)) {
            throw ApiException.badRequest("The period is at most " + MAX_DAYS + " days");
        }
        LocalDateTime now = LocalDateTime.now(clock);
        // Deactivated medicines keep their history, so look the rows up by id and not by the active flag.
        List<DoseLog> list = doses.findForPatient(patientId, from.atStartOfDay(), to.plusDays(1).atStartOfDay()).stream()
                .filter(d -> d.getStatus() != DoseStatus.PENDING || !d.getScheduledAt().isAfter(now))
                .toList();

        Map<Long, Schedule> scheduleById = schedules.findAllById(
                list.stream().map(DoseLog::getScheduleId).collect(Collectors.toSet())).stream()
                .collect(Collectors.toMap(Schedule::getId, s -> s));
        Map<Long, Medication> medById = medications.findAllById(
                scheduleById.values().stream().map(Schedule::getMedId).collect(Collectors.toSet())).stream()
                .collect(Collectors.toMap(Medication::getId, m -> m));

        Map<Long, int[]> perMed = new LinkedHashMap<>();
        Map<LocalDate, int[]> perDay = new TreeMap<>();
        int[] total = new int[3];
        for (DoseLog d : list) {
            int slot = switch (d.getStatus()) {
                case TAKEN -> 0;
                case SKIPPED -> 1;
                case MISSED -> 2;
                case PENDING -> 2;   // a pending dose whose time passed is counted as missed until the job marks it
            };
            Long medId = scheduleById.get(d.getScheduleId()).getMedId();
            perMed.computeIfAbsent(medId, k -> new int[3])[slot]++;
            perDay.computeIfAbsent(d.getScheduledAt().toLocalDate(), k -> new int[3])[slot]++;
            total[slot]++;
        }

        List<MedicationAdherence> meds = perMed.entrySet().stream().map(e -> {
            Medication m = medById.get(e.getKey());
            Counts c = counts(e.getValue());
            return new MedicationAdherence(m.getId(), m.getName(), m.getDosage(), c, c.percent());
        }).sorted(Comparator.comparing(MedicationAdherence::name)).toList();
        List<DayAdherence> days = perDay.entrySet().stream().map(e -> {
            Counts c = counts(e.getValue());
            return new DayAdherence(e.getKey(), c, c.percent());
        }).toList();
        Counts totals = counts(total);
        return new AdherenceReport(patient.getFullName(), from, to, totals, totals.percent(), meds, days);
    }

    private static Counts counts(int[] a) {
        return new Counts(a[0], a[1], a[2]);
    }
}

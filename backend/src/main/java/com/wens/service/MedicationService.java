package com.wens.service;

import com.wens.dto.MedicationDtos.*;
import com.wens.entity.DoseLog;
import com.wens.entity.Medication;
import com.wens.entity.Schedule;
import com.wens.exception.ApiException;
import com.wens.repository.DoseLogRepository;
import com.wens.repository.MedicationRepository;
import com.wens.repository.ScheduleRepository;
import com.wens.security.AuthUser;
import java.time.Clock;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class MedicationService {

    private final MedicationRepository medications;
    private final ScheduleRepository schedules;
    private final DoseLogRepository doses;
    private final AccessService access;
    private final Clock clock;

    public MedicationService(MedicationRepository medications, ScheduleRepository schedules, DoseLogRepository doses,
                             AccessService access, Clock clock) {
        this.medications = medications;
        this.schedules = schedules;
        this.doses = doses;
        this.access = access;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public List<MedicationDto> list(AuthUser user, Long patientId) {
        access.requireLinked(user, patientId);
        List<Medication> meds = medications.findByPatientIdAndActiveTrueOrderByNameAsc(patientId);
        Map<Long, List<Schedule>> byMed = activeSchedules(meds);
        return meds.stream().map(m -> toDto(m, byMed.getOrDefault(m.getId(), List.of()))).toList();
    }

    public MedicationDto create(AuthUser caregiver, Long patientId, MedicationRequest r) {
        access.requireCaregiver(caregiver, patientId);
        Medication m = medications.save(new Medication(patientId, r.name().trim(), r.dosage().trim(),
                r.instructions(), r.photoUrl()));
        List<Schedule> created = r.schedules() == null ? List.of()
                : r.schedules().stream().map(s -> newSchedule(m, s)).toList();
        return toDto(m, created);
    }

    public MedicationDto update(AuthUser caregiver, Long medId, MedicationRequest r) {
        Medication m = requireOwnedMedication(caregiver, medId);
        m.setName(r.name().trim());
        m.setDosage(r.dosage().trim());
        m.setInstructions(r.instructions());
        m.setPhotoUrl(r.photoUrl());
        return toDto(m, schedules.findByMedIdInAndActiveTrueOrderByTimeOfDayAsc(List.of(medId)));
    }

    /** Past doses stay in the history; doses that have not happened yet are removed (FR-12). */
    public void delete(AuthUser caregiver, Long medId) {
        Medication m = requireOwnedMedication(caregiver, medId);
        m.setActive(false);
        List<Schedule> active = schedules.findByMedIdInAndActiveTrueOrderByTimeOfDayAsc(List.of(medId));
        active.forEach(s -> s.setActive(false));
        removeFutureDoses(active);
    }

    public ScheduleDto addSchedule(AuthUser caregiver, Long medId, ScheduleRequest r) {
        Medication m = requireOwnedMedication(caregiver, medId);
        return toDto(newSchedule(m, r));
    }

    public void deleteSchedule(AuthUser caregiver, Long scheduleId) {
        Schedule s = schedules.findById(scheduleId).filter(Schedule::isActive)
                .orElseThrow(() -> ApiException.notFound("Schedule not found"));
        requireOwnedMedication(caregiver, s.getMedId());
        s.setActive(false);
        removeFutureDoses(List.of(s));
    }

    /**
     * Doses of one day. Rows for today and later days are created on first request, so they exist
     * for the reminder and missed-dose jobs of Sprint 3. Earlier days only show what was recorded.
     */
    public List<DoseDto> doses(AuthUser user, Long patientId, LocalDate date) {
        access.requireLinked(user, patientId);
        LocalDate day = date == null ? LocalDate.now(clock) : date;
        if (!day.isBefore(LocalDate.now(clock))) {
            generateDoses(patientId, day);
        }
        List<DoseLog> logs = doses.findForPatient(patientId, day.atStartOfDay(), day.plusDays(1).atStartOfDay());
        Map<Long, Schedule> sched = schedules.findAllById(logs.stream().map(DoseLog::getScheduleId).distinct().toList())
                .stream().collect(Collectors.toMap(Schedule::getId, Function.identity()));
        Map<Long, Medication> meds = medications.findAllById(sched.values().stream().map(Schedule::getMedId).distinct().toList())
                .stream().collect(Collectors.toMap(Medication::getId, Function.identity()));
        return logs.stream().map(d -> {
            Medication m = meds.get(sched.get(d.getScheduleId()).getMedId());
            return new DoseDto(d.getId(), m.getId(), m.getName(), m.getDosage(), d.getScheduledAt(), d.getStatus(), d.getActionAt());
        }).toList();
    }

    private void generateDoses(Long patientId, LocalDate day) {
        List<Medication> meds = medications.findByPatientIdAndActiveTrueOrderByNameAsc(patientId);
        if (meds.isEmpty()) {
            return;
        }
        for (List<Schedule> list : activeSchedules(meds).values()) {
            for (Schedule s : list) {
                LocalDateTime at = day.atTime(s.getTimeOfDay());
                if (s.days().contains(day.getDayOfWeek()) && !doses.existsByScheduleIdAndScheduledAt(s.getId(), at)) {
                    doses.save(new DoseLog(s.getId(), at));
                }
            }
        }
    }

    private Schedule newSchedule(Medication m, ScheduleRequest r) {
        Schedule s = schedules.save(new Schedule(m.getId(), r.timeOfDay().withSecond(0).withNano(0), r.daysOfWeek()));
        return s;
    }

    private void removeFutureDoses(List<Schedule> list) {
        if (!list.isEmpty()) {
            doses.deleteFuturePending(list.stream().map(Schedule::getId).toList(), LocalDateTime.now(clock));
        }
    }

    private Medication requireOwnedMedication(AuthUser caregiver, Long medId) {
        Medication m = medications.findById(medId).filter(Medication::isActive)
                .orElseThrow(() -> ApiException.notFound("Medication not found"));
        access.requireCaregiver(caregiver, m.getPatientId());
        return m;
    }

    private Map<Long, List<Schedule>> activeSchedules(List<Medication> meds) {
        if (meds.isEmpty()) {
            return Map.of();
        }
        return schedules.findByMedIdInAndActiveTrueOrderByTimeOfDayAsc(meds.stream().map(Medication::getId).toList())
                .stream().collect(Collectors.groupingBy(Schedule::getMedId));
    }

    private MedicationDto toDto(Medication m, List<Schedule> list) {
        return new MedicationDto(m.getId(), m.getName(), m.getDosage(), m.getInstructions(), m.getPhotoUrl(),
                list.stream().map(this::toDto).toList());
    }

    private ScheduleDto toDto(Schedule s) {
        return new ScheduleDto(s.getId(), s.getTimeOfDay(), s.days());
    }
}

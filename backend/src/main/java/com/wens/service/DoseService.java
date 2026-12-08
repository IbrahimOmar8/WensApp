package com.wens.service;

import com.wens.dto.MedicationDtos.*;
import com.wens.entity.DoseLog;
import com.wens.entity.DoseStatus;
import com.wens.entity.Medication;
import com.wens.entity.Schedule;
import com.wens.exception.ApiException;
import com.wens.repository.DoseLogRepository;
import com.wens.repository.MedicationRepository;
import com.wens.repository.ScheduleRepository;
import com.wens.security.AuthUser;
import java.time.Clock;
import java.time.LocalDateTime;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** UC-12: the patient (or a caregiver) answers a reminder. */
@Service
@Transactional
public class DoseService {

    public static final int MAX_SNOOZES = 3;

    private final DoseLogRepository doses;
    private final ScheduleRepository schedules;
    private final MedicationRepository medications;
    private final AccessService access;
    private final Clock clock;

    public DoseService(DoseLogRepository doses, ScheduleRepository schedules, MedicationRepository medications,
                       AccessService access, Clock clock) {
        this.doses = doses;
        this.schedules = schedules;
        this.medications = medications;
        this.access = access;
        this.clock = clock;
    }

    public DoseDto act(AuthUser user, Long doseId, DoseActionRequest r) {
        DoseLog d = doses.findById(doseId).orElseThrow(() -> ApiException.notFound("Dose not found"));
        Schedule s = schedules.findById(d.getScheduleId()).orElseThrow();
        Medication m = medications.findById(s.getMedId()).orElseThrow();
        access.requireLinked(user, m.getPatientId());

        LocalDateTime now = LocalDateTime.now(clock);
        LocalDateTime at = r.actionAt() == null || r.actionAt().isAfter(now) ? now : r.actionAt();

        switch (r.action()) {
            case TAKEN -> {
                // A dose that was marked MISSED can still be recorded as given (FR-19).
                if (d.getStatus() != DoseStatus.PENDING && d.getStatus() != DoseStatus.MISSED) {
                    throw ApiException.conflict("The dose already has the status " + d.getStatus());
                }
                d.act(DoseStatus.TAKEN, user.id(), at);
            }
            case SKIPPED -> {
                requirePending(d);
                d.act(DoseStatus.SKIPPED, user.id(), at);
            }
            case SNOOZE -> {
                requirePending(d);
                if (d.getSnoozeCount() >= MAX_SNOOZES) {
                    throw ApiException.conflict("A dose can be snoozed at most " + MAX_SNOOZES + " times");
                }
                d.snooze();
            }
        }
        return new DoseDto(d.getId(), m.getId(), m.getName(), m.getDosage(), d.getScheduledAt(), d.getStatus(),
                d.getActionAt(), d.getSnoozeCount());
    }

    private static void requirePending(DoseLog d) {
        if (d.getStatus() != DoseStatus.PENDING) {
            throw ApiException.conflict("The dose already has the status " + d.getStatus());
        }
    }
}

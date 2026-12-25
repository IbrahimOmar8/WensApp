package com.wens.service;

import com.wens.entity.Alert;
import com.wens.entity.AlertType;
import com.wens.entity.DoseLog;
import com.wens.entity.DoseStatus;
import com.wens.entity.Medication;
import com.wens.entity.Schedule;
import com.wens.repository.AlertRepository;
import com.wens.repository.DoseLogRepository;
import com.wens.repository.MedicationRepository;
import com.wens.repository.ScheduleRepository;
import java.time.Clock;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** UC-16: marks overdue doses as MISSED, creates the alert and pushes it to the caregivers. */
@Service
public class MissedDoseService {

    /** FR-17: time after the scheduled time in which the patient can still answer. */
    public static final Duration GRACE = Duration.ofMinutes(30);
    /** FR-16: each snooze moves the deadline by the snooze length. */
    public static final Duration SNOOZE = Duration.ofMinutes(10);

    private final DoseLogRepository doses;
    private final ScheduleRepository schedules;
    private final MedicationRepository medications;
    private final AlertRepository alerts;
    private final Notifier notifier;
    private final Clock clock;

    public MissedDoseService(DoseLogRepository doses, ScheduleRepository schedules, MedicationRepository medications,
                             AlertRepository alerts, Notifier notifier, Clock clock) {
        this.doses = doses;
        this.schedules = schedules;
        this.medications = medications;
        this.alerts = alerts;
        this.notifier = notifier;
        this.clock = clock;
    }

    /** @return the number of doses that became MISSED */
    @Transactional
    public int markMissed() {
        LocalDateTime now = LocalDateTime.now(clock);
        List<DoseLog> candidates = doses.findByStatusAndScheduledAtBefore(DoseStatus.PENDING, now.minus(GRACE));
        int count = 0;
        for (DoseLog d : candidates) {
            LocalDateTime deadline = d.getScheduledAt().plus(GRACE).plus(SNOOZE.multipliedBy(d.getSnoozeCount()));
            if (!now.isAfter(deadline)) {
                continue;
            }
            Schedule s = schedules.findById(d.getScheduleId()).orElseThrow();
            Medication m = medications.findById(s.getMedId()).orElseThrow();
            d.setStatus(DoseStatus.MISSED);
            String message = "Missed dose: " + m.getName() + " " + m.getDosage() + " at "
                    + d.getScheduledAt().format(DateTimeFormatter.ofPattern("HH:mm"));
            alerts.save(new Alert(m.getPatientId(), d.getId(), AlertType.MISSED_DOSE, message, now));
            notifier.toCaregivers(m.getPatientId(), "Missed dose", message,
                    Map.of("type", "MISSED_DOSE", "patientId", String.valueOf(m.getPatientId())), false);
            count++;
        }
        return count;
    }
}

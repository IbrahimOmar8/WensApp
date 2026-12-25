package com.wens.job;

import com.wens.entity.PatientProfile;
import com.wens.repository.PatientProfileRepository;
import com.wens.service.DoseGenerator;
import com.wens.service.LocationService;
import com.wens.service.AppointmentReminderService;
import com.wens.service.MissedDoseService;
import java.time.Clock;
import java.time.LocalDate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class ScheduledJobs {

    private static final Logger log = LoggerFactory.getLogger(ScheduledJobs.class);

    private final MissedDoseService missed;
    private final AppointmentReminderService appointmentReminders;
    private final LocationService locations;
    private final DoseGenerator generator;
    private final PatientProfileRepository patients;
    private final Clock clock;

    public ScheduledJobs(MissedDoseService missed, AppointmentReminderService appointmentReminders, LocationService locations, DoseGenerator generator, PatientProfileRepository patients, Clock clock) {
        this.missed = missed;
        this.appointmentReminders = appointmentReminders;
        this.locations = locations;
        this.generator = generator;
        this.patients = patients;
        this.clock = clock;
    }

    /** Every minute (UC-16). */
    @Scheduled(initialDelay = 60_000, fixedDelay = 60_000)
    public void markMissedDoses() {
        try {
            int n = missed.markMissed();
            if (n > 0) {
                log.info("{} dose(s) marked as missed", n);
            }
        } catch (RuntimeException e) {
            log.error("Missed dose job failed", e);
        }
    }

    /** Every minute (FR-23). */
    @Scheduled(initialDelay = 60_000, fixedDelay = 60_000)
    public void sendAppointmentReminders() {
        try {
            int n = appointmentReminders.sendDue();
            if (n > 0) {
                log.info("{} appointment reminder(s) sent", n);
            }
        } catch (RuntimeException e) {
            log.error("Appointment reminder job failed", e);
        }
    }

    /** Every night at 03:00 (BR-07). */
    @Scheduled(cron = "0 0 3 * * *")
    public void purgeOldLocations() {
        try {
            int n = locations.purgeOld();
            if (n > 0) {
                log.info("{} old location record(s) removed", n);
            }
        } catch (RuntimeException e) {
            log.error("Location cleanup failed", e);
        }
    }

    /** Every hour: today and tomorrow exist for every patient, so the missed-dose job can see them. */
    @Scheduled(initialDelay = 30_000, fixedDelay = 3_600_000)
    public void generateDoses() {
        try {
            LocalDate today = LocalDate.now(clock);
            for (PatientProfile p : patients.findAll()) {
                generator.ensure(p.getId(), today);
                generator.ensure(p.getId(), today.plusDays(1));
            }
        } catch (RuntimeException e) {
            log.error("Dose generation job failed", e);
        }
    }
}

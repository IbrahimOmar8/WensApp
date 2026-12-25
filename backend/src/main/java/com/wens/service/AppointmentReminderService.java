package com.wens.service;

import com.wens.entity.Appointment;
import com.wens.repository.AppointmentRepository;
import com.wens.repository.PatientProfileRepository;
import java.time.Clock;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** FR-23: a reminder one day and one hour before an appointment, to the caregivers and the patient device. */
@Service
public class AppointmentReminderService {

    private final AppointmentRepository appointments;
    private final PatientProfileRepository patients;
    private final Notifier notifier;
    private final Clock clock;

    public AppointmentReminderService(AppointmentRepository appointments, PatientProfileRepository patients,
                                      Notifier notifier, Clock clock) {
        this.appointments = appointments;
        this.patients = patients;
        this.notifier = notifier;
        this.clock = clock;
    }

    /** @return the number of reminders sent */
    @Transactional
    public int sendDue() {
        LocalDateTime now = LocalDateTime.now(clock);
        List<Appointment> due = appointments.findDue(now, now.plus(Duration.ofHours(24)));
        int sent = 0;
        for (Appointment a : due) {
            boolean hourDue = !a.isRemindedHour() && !a.getDateTime().isAfter(now.plusHours(1));
            boolean dayDue = !a.isRemindedDay() && !hourDue;
            if (!hourDue && !dayDue) {
                continue;
            }
            patients.findById(a.getPatientId()).ifPresent(p -> {
                String when = a.getDateTime().format(DateTimeFormatter.ofPattern("EEE d MMM HH:mm"));
                String body = a.getTitle() + (a.getPlace() == null ? "" : " at " + a.getPlace()) + ", " + when;
                notifier.toEveryone(p, hourDue ? "Appointment in 1 hour" : "Appointment tomorrow", body,
                        Map.of("type", "APPOINTMENT", "patientId", String.valueOf(p.getId())));
            });
            // A reminder one hour before also covers the day reminder, so a late created appointment is not announced twice.
            a.setRemindedDay(true);
            if (hourDue) {
                a.setRemindedHour(true);
            }
            sent++;
        }
        return sent;
    }
}

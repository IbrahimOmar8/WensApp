package com.wens.service;

import com.wens.dto.AppointmentDtos.*;
import com.wens.entity.Appointment;
import com.wens.exception.ApiException;
import com.wens.repository.AppointmentRepository;
import com.wens.security.AuthUser;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** FR-22: doctor appointments of a patient. */
@Service
@Transactional
public class AppointmentService {

    private final AppointmentRepository appointments;
    private final AccessService access;
    private final Clock clock;

    public AppointmentService(AppointmentRepository appointments, AccessService access, Clock clock) {
        this.appointments = appointments;
        this.access = access;
        this.clock = clock;
    }

    /** Appointments from now on, soonest first. Patients can read them too. */
    @Transactional(readOnly = true)
    public List<AppointmentDto> upcoming(AuthUser user, Long patientId) {
        access.requireLinked(user, patientId);
        return appointments.findByPatientIdAndDateTimeGreaterThanEqualOrderByDateTimeAsc(patientId, LocalDateTime.now(clock))
                .stream().map(this::toDto).toList();
    }

    public AppointmentDto create(AuthUser caregiver, Long patientId, AppointmentRequest r) {
        access.requireCaregiver(caregiver, patientId);
        requireFuture(r.dateTime());
        return toDto(appointments.save(new Appointment(patientId, r.title().trim(), r.dateTime(), clean(r.place()), clean(r.notes()))));
    }

    public AppointmentDto update(AuthUser caregiver, Long id, AppointmentRequest r) {
        Appointment a = find(caregiver, id);
        requireFuture(r.dateTime());
        a.update(r.title().trim(), r.dateTime(), clean(r.place()), clean(r.notes()));
        return toDto(a);
    }

    public void delete(AuthUser caregiver, Long id) {
        appointments.delete(find(caregiver, id));
    }

    private Appointment find(AuthUser caregiver, Long id) {
        Appointment a = appointments.findById(id).orElseThrow(() -> ApiException.notFound("Appointment not found"));
        access.requireCaregiver(caregiver, a.getPatientId());
        return a;
    }

    private void requireFuture(LocalDateTime t) {
        if (t.isBefore(LocalDateTime.now(clock))) {
            throw ApiException.badRequest("The appointment must be in the future");
        }
    }

    private static String clean(String s) {
        return s == null || s.isBlank() ? null : s.trim();
    }

    private AppointmentDto toDto(Appointment a) {
        return new AppointmentDto(a.getId(), a.getTitle(), a.getDateTime(), a.getPlace(), a.getNotes());
    }
}

package com.wens.repository;

import com.wens.entity.Appointment;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface AppointmentRepository extends JpaRepository<Appointment, Long> {

    List<Appointment> findByPatientIdAndDateTimeGreaterThanEqualOrderByDateTimeAsc(Long patientId, LocalDateTime from);

    /** Appointments in the future that still wait for a reminder inside the next 24 hours. */
    @Query("select a from Appointment a where a.dateTime > :now and a.dateTime <= :limit "
            + "and (a.remindedDay = false or a.remindedHour = false)")
    List<Appointment> findDue(@Param("now") LocalDateTime now, @Param("limit") LocalDateTime limit);
}

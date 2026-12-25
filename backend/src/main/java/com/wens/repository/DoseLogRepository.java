package com.wens.repository;

import com.wens.entity.DoseLog;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface DoseLogRepository extends JpaRepository<DoseLog, Long> {

    List<DoseLog> findByStatusAndScheduledAtBefore(com.wens.entity.DoseStatus status, LocalDateTime before);

    boolean existsByScheduleIdAndScheduledAt(Long scheduleId, LocalDateTime scheduledAt);

    @Query("select d from DoseLog d join Schedule s on d.scheduleId = s.id join Medication m on s.medId = m.id "
            + "where m.patientId = :patientId and d.scheduledAt >= :from and d.scheduledAt < :to "
            + "order by d.scheduledAt, d.id")
    List<DoseLog> findForPatient(@Param("patientId") Long patientId,
                                 @Param("from") LocalDateTime from, @Param("to") LocalDateTime to);

    /** Removes doses that have not happened yet. Past doses and doses with an action stay (FR-12). */
    @Modifying
    @Query("delete from DoseLog d where d.scheduleId in :scheduleIds and d.status = com.wens.entity.DoseStatus.PENDING "
            + "and d.scheduledAt > :now")
    int deleteFuturePending(@Param("scheduleIds") Collection<Long> scheduleIds, @Param("now") LocalDateTime now);
}

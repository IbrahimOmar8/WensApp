package com.wens.repository;

import com.wens.entity.LocationRecord;
import java.time.LocalDateTime;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface LocationRecordRepository extends JpaRepository<LocationRecord, Long> {

    Optional<LocationRecord> findFirstByPatientIdOrderByRecordedAtDescIdDesc(Long patientId);

    /** BR-07: records older than the retention period are removed. */
    @Modifying
    @Query("delete from LocationRecord l where l.recordedAt < :before")
    int deleteOlderThan(@Param("before") LocalDateTime before);
}

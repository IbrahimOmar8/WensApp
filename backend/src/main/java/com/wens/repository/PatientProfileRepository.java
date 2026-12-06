package com.wens.repository;

import com.wens.entity.PatientProfile;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface PatientProfileRepository extends JpaRepository<PatientProfile, Long> {
    Optional<PatientProfile> findByInviteCode(String inviteCode);
    Optional<PatientProfile> findByUserId(Long userId);

    @Query("select p from PatientProfile p where p.id in "
            + "(select l.patientId from CareLink l where l.caregiverId = :caregiverId) order by p.fullName")
    List<PatientProfile> findByCaregiver(@Param("caregiverId") Long caregiverId);
}

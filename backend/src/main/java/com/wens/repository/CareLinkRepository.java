package com.wens.repository;

import com.wens.entity.CareLink;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CareLinkRepository extends JpaRepository<CareLink, Long> {
    boolean existsByPatientIdAndCaregiverId(Long patientId, Long caregiverId);
}

package com.wens.repository;

import com.wens.entity.CareLink;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface CareLinkRepository extends JpaRepository<CareLink, Long> {
    List<CareLink> findByPatientId(Long patientId);

    boolean existsByPatientIdAndCaregiverId(Long patientId, Long caregiverId);
}

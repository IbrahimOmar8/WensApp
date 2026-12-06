package com.wens.repository;

import com.wens.entity.EmergencyContact;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface EmergencyContactRepository extends JpaRepository<EmergencyContact, Long> {
    List<EmergencyContact> findByPatientIdOrderByIdAsc(Long patientId);
    long countByPatientId(Long patientId);
}

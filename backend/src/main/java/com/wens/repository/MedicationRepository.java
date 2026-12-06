package com.wens.repository;

import com.wens.entity.Medication;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface MedicationRepository extends JpaRepository<Medication, Long> {
    List<Medication> findByPatientIdAndActiveTrueOrderByNameAsc(Long patientId);
}

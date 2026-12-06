package com.wens.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "care_link")
public class CareLink {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "patient_id", nullable = false)
    private Long patientId;

    @Column(name = "caregiver_id", nullable = false)
    private Long caregiverId;

    protected CareLink() { }

    public CareLink(Long patientId, Long caregiverId) {
        this.patientId = patientId;
        this.caregiverId = caregiverId;
    }

    public Long getId() { return id; }
    public Long getPatientId() { return patientId; }
    public Long getCaregiverId() { return caregiverId; }
}

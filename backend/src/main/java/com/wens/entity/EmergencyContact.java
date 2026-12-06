package com.wens.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "emergency_contact")
public class EmergencyContact {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "patient_id", nullable = false)
    private Long patientId;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String phone;

    private String relationship;

    protected EmergencyContact() { }

    public EmergencyContact(Long patientId, String name, String phone, String relationship) {
        this.patientId = patientId;
        this.name = name;
        this.phone = phone;
        this.relationship = relationship;
    }

    public Long getId() { return id; }
    public Long getPatientId() { return patientId; }
    public String getName() { return name; }
    public String getPhone() { return phone; }
    public String getRelationship() { return relationship; }
}

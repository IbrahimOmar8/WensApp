package com.wens.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "alert")
public class Alert {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "patient_id", nullable = false)
    private Long patientId;

    @Column(name = "dose_id")
    private Long doseId;

    @Column(name = "acknowledged_by")
    private Long acknowledgedBy;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AlertType type;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private AlertStatus status = AlertStatus.OPEN;

    private String message;

    @Column(name = "created_at", nullable = false)
    private LocalDateTime createdAt;

    protected Alert() { }

    public Alert(Long patientId, Long doseId, AlertType type, String message, LocalDateTime createdAt) {
        this.patientId = patientId;
        this.doseId = doseId;
        this.type = type;
        this.message = message;
        this.createdAt = createdAt;
    }

    public void acknowledge(Long userId) {
        this.status = AlertStatus.ACKNOWLEDGED;
        this.acknowledgedBy = userId;
    }

    public Long getId() { return id; }
    public Long getPatientId() { return patientId; }
    public Long getDoseId() { return doseId; }
    public Long getAcknowledgedBy() { return acknowledgedBy; }
    public AlertType getType() { return type; }
    public AlertStatus getStatus() { return status; }
    public String getMessage() { return message; }
    public LocalDateTime getCreatedAt() { return createdAt; }
}

package com.wens.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "location_record")
public class LocationRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "patient_id", nullable = false)
    private Long patientId;

    @Column(nullable = false, precision = 9, scale = 6)
    private BigDecimal latitude;

    @Column(nullable = false, precision = 9, scale = 6)
    private BigDecimal longitude;

    @Column(name = "battery_level")
    private Integer batteryLevel;

    @Column(name = "recorded_at", nullable = false)
    private LocalDateTime recordedAt;

    protected LocationRecord() { }

    public LocationRecord(Long patientId, BigDecimal latitude, BigDecimal longitude, Integer batteryLevel, LocalDateTime recordedAt) {
        this.patientId = patientId;
        this.latitude = latitude;
        this.longitude = longitude;
        this.batteryLevel = batteryLevel;
        this.recordedAt = recordedAt;
    }

    public Long getId() { return id; }
    public Long getPatientId() { return patientId; }
    public BigDecimal getLatitude() { return latitude; }
    public BigDecimal getLongitude() { return longitude; }
    public Integer getBatteryLevel() { return batteryLevel; }
    public LocalDateTime getRecordedAt() { return recordedAt; }
}

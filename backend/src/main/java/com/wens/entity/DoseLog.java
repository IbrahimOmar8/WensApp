package com.wens.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "dose_log")
public class DoseLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "schedule_id", nullable = false)
    private Long scheduleId;

    @Column(name = "action_by")
    private Long actionBy;

    @Column(name = "scheduled_at", nullable = false)
    private LocalDateTime scheduledAt;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private DoseStatus status = DoseStatus.PENDING;

    @Column(name = "action_at")
    private LocalDateTime actionAt;

    @Column(name = "snooze_count", nullable = false)
    private int snoozeCount;

    protected DoseLog() { }

    public DoseLog(Long scheduleId, LocalDateTime scheduledAt) {
        this.scheduleId = scheduleId;
        this.scheduledAt = scheduledAt;
    }

    public Long getId() { return id; }
    public Long getScheduleId() { return scheduleId; }
    public Long getActionBy() { return actionBy; }
    public LocalDateTime getScheduledAt() { return scheduledAt; }
    public DoseStatus getStatus() { return status; }
    public void setStatus(DoseStatus status) { this.status = status; }
    public LocalDateTime getActionAt() { return actionAt; }
    public int getSnoozeCount() { return snoozeCount; }
}

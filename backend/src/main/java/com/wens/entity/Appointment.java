package com.wens.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "appointment")
public class Appointment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "patient_id", nullable = false)
    private Long patientId;

    @Column(nullable = false)
    private String title;

    @Column(name = "date_time", nullable = false)
    private LocalDateTime dateTime;

    private String place;
    private String notes;

    @Column(name = "reminded_day", nullable = false)
    private boolean remindedDay;

    @Column(name = "reminded_hour", nullable = false)
    private boolean remindedHour;

    protected Appointment() { }

    public Appointment(Long patientId, String title, LocalDateTime dateTime, String place, String notes) {
        this.patientId = patientId;
        this.title = title;
        this.dateTime = dateTime;
        this.place = place;
        this.notes = notes;
    }

    /** Changing the time starts the reminders again. */
    public void update(String title, LocalDateTime dateTime, String place, String notes) {
        if (!dateTime.equals(this.dateTime)) {
            remindedDay = false;
            remindedHour = false;
        }
        this.title = title;
        this.dateTime = dateTime;
        this.place = place;
        this.notes = notes;
    }

    public Long getId() { return id; }
    public Long getPatientId() { return patientId; }
    public String getTitle() { return title; }
    public LocalDateTime getDateTime() { return dateTime; }
    public String getPlace() { return place; }
    public String getNotes() { return notes; }
    public boolean isRemindedDay() { return remindedDay; }
    public void setRemindedDay(boolean remindedDay) { this.remindedDay = remindedDay; }
    public boolean isRemindedHour() { return remindedHour; }
    public void setRemindedHour(boolean remindedHour) { this.remindedHour = remindedHour; }
}

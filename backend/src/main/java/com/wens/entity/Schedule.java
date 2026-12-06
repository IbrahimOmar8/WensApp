package com.wens.entity;

import jakarta.persistence.*;
import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.Arrays;
import java.util.EnumSet;
import java.util.Set;
import java.util.stream.Collectors;

@Entity
@Table(name = "schedule")
public class Schedule {

    public static final String ALL = "ALL";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "med_id", nullable = false)
    private Long medId;

    @Column(name = "time_of_day", nullable = false)
    private LocalTime timeOfDay;

    /** "ALL" or a list such as "MON,WED,FRI". */
    @Column(name = "days_of_week", nullable = false)
    private String daysOfWeek = ALL;

    @Column(name = "is_active", nullable = false)
    private boolean active = true;

    protected Schedule() { }

    public Schedule(Long medId, LocalTime timeOfDay, Set<DayOfWeek> days) {
        this.medId = medId;
        this.timeOfDay = timeOfDay;
        this.daysOfWeek = days == null || days.isEmpty() || days.size() == 7
                ? ALL
                : EnumSet.copyOf(days).stream().map(d -> d.name().substring(0, 3)).collect(Collectors.joining(","));
    }

    /** The weekdays of this schedule. All seven days when the value is "ALL". */
    public Set<DayOfWeek> days() {
        if (ALL.equals(daysOfWeek)) {
            return EnumSet.allOf(DayOfWeek.class);
        }
        Set<String> codes = Arrays.stream(daysOfWeek.split(",")).map(String::trim).collect(Collectors.toSet());
        Set<DayOfWeek> days = EnumSet.noneOf(DayOfWeek.class);
        for (DayOfWeek d : DayOfWeek.values()) {
            if (codes.contains(d.name().substring(0, 3))) {
                days.add(d);
            }
        }
        return days;
    }

    public Long getId() { return id; }
    public Long getMedId() { return medId; }
    public LocalTime getTimeOfDay() { return timeOfDay; }
    public String getDaysOfWeek() { return daysOfWeek; }
    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }
}

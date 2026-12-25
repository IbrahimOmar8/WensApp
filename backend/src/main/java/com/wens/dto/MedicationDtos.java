package com.wens.dto;

import com.wens.entity.DoseStatus;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.DayOfWeek;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;
import java.util.Set;

public final class MedicationDtos {
    private MedicationDtos() { }

    /** An empty or missing daysOfWeek means every day. */
    public record ScheduleRequest(@NotNull LocalTime timeOfDay, Set<DayOfWeek> daysOfWeek) { }

    public record ScheduleDto(Long id, LocalTime timeOfDay, Set<DayOfWeek> daysOfWeek) { }

    public record MedicationRequest(
            @NotBlank @Size(max = 100) String name,
            @NotBlank @Size(max = 100) String dosage,
            @Size(max = 255) String instructions,
            @Size(max = 255) String photoUrl,
            @Valid List<ScheduleRequest> schedules) { }

    public record MedicationDto(Long id, String name, String dosage, String instructions, String photoUrl,
                                List<ScheduleDto> schedules) { }

    public record DoseDto(Long id, Long medicationId, String medicationName, String dosage,
                          LocalDateTime scheduledAt, DoseStatus status, LocalDateTime actionAt, int snoozeCount) { }

    public enum DoseAction { TAKEN, SKIPPED, SNOOZE }

    /** actionAt is the phone time of an action that was queued offline; the server never accepts a future time. */
    public record DoseActionRequest(@NotNull DoseAction action, LocalDateTime actionAt) { }
}

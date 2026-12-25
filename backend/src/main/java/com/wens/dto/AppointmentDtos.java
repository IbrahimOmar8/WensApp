package com.wens.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDateTime;

public final class AppointmentDtos {
    private AppointmentDtos() { }

    public record AppointmentRequest(
            @NotBlank @Size(max = 150) String title,
            @NotNull LocalDateTime dateTime,
            @Size(max = 150) String place,
            @Size(max = 255) String notes) { }

    public record AppointmentDto(Long id, String title, LocalDateTime dateTime, String place, String notes) { }
}

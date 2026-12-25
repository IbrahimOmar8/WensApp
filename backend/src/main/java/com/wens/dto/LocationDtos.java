package com.wens.dto;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.LocalDateTime;

public final class LocationDtos {
    private LocationDtos() { }

    public record LocationRequest(
            @NotNull @DecimalMin("-90") @DecimalMax("90") BigDecimal latitude,
            @NotNull @DecimalMin("-180") @DecimalMax("180") BigDecimal longitude,
            @Min(0) @Max(100) Integer batteryLevel,
            LocalDateTime recordedAt) { }

    public record LocationDto(BigDecimal latitude, BigDecimal longitude, Integer batteryLevel, LocalDateTime recordedAt) { }

    /** The location is optional: an SOS must work even when the phone has no fix. */
    public record SosRequest(
            @DecimalMin("-90") @DecimalMax("90") BigDecimal latitude,
            @DecimalMin("-180") @DecimalMax("180") BigDecimal longitude,
            @Min(0) @Max(100) Integer batteryLevel) { }
}

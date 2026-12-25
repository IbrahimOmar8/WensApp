package com.wens.dto;

import com.wens.entity.AlertStatus;
import com.wens.entity.AlertType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.time.LocalDateTime;

public final class AlertDtos {
    private AlertDtos() { }

    public record AlertDto(Long id, AlertType type, AlertStatus status, String message, LocalDateTime createdAt,
                           Long acknowledgedBy) { }

    public record DeviceRequest(@NotBlank @Size(max = 255) String fcmToken, @Size(max = 20) String platform) { }
}

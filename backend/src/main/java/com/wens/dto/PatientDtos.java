package com.wens.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.time.LocalDateTime;

public final class PatientDtos {
    private PatientDtos() { }

    public record CreatePatientRequest(
            @NotBlank @Size(max = 100) String fullName,
            LocalDate dateOfBirth) { }

    /** Short form used in lists and after linking. */
    public record PatientDto(Long id, String fullName, boolean linked) { }

    public record InviteCodeDto(String code, LocalDateTime expiresAt) { }

    public record LinkRequest(@NotBlank @Pattern(regexp = "\\d{6}", message = "must be 6 digits") String code) { }

    public record ProfileDto(
            Long id,
            String fullName,
            LocalDate dateOfBirth,
            String gender,
            String bloodType,
            String diagnosis,
            String allergies,
            String doctorName,
            String doctorPhone,
            String notes) { }

    public record UpdateProfileRequest(
            @NotBlank @Size(max = 100) String fullName,
            LocalDate dateOfBirth,
            @Size(max = 10) String gender,
            @Size(max = 5) String bloodType,
            @Size(max = 255) String diagnosis,
            @Size(max = 255) String allergies,
            @Size(max = 100) String doctorName,
            @Size(max = 20) String doctorPhone,
            String notes) { }

    public record ContactDto(Long id, String name, String phone, String relationship) { }

    public record ContactRequest(
            @NotBlank @Size(max = 100) String name,
            @NotBlank @Size(max = 20) String phone,
            @Size(max = 50) String relationship) { }
}

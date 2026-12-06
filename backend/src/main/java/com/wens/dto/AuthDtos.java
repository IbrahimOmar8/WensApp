package com.wens.dto;

import com.wens.entity.Role;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public final class AuthDtos {
    private AuthDtos() { }

    public record RegisterRequest(
            @NotBlank @Size(max = 100) String fullName,
            @NotBlank @Email @Size(max = 150) String email,
            @NotBlank @Size(min = 8, max = 72, message = "must be 8 to 72 characters") String password,
            @Size(max = 20) String phone,
            @NotNull Role role) { }

    public record LoginRequest(@NotBlank String email, @NotBlank String password) { }

    public record UserDto(Long id, String fullName, String email, Role role) { }

    public record AuthResponse(String token, UserDto user) { }
}

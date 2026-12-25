package com.wens.controller;

import com.wens.dto.AppointmentDtos.*;
import com.wens.security.AuthUser;
import com.wens.service.AppointmentService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class AppointmentController {

    private final AppointmentService service;

    public AppointmentController(AppointmentService service) {
        this.service = service;
    }

    @GetMapping("/patients/{patientId}/appointments")
    public List<AppointmentDto> upcoming(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId) {
        return service.upcoming(user, patientId);
    }

    @PostMapping("/patients/{patientId}/appointments")
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasRole('CAREGIVER')")
    public AppointmentDto create(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId,
                                 @Valid @RequestBody AppointmentRequest r) {
        return service.create(user, patientId, r);
    }

    @PutMapping("/appointments/{id}")
    @PreAuthorize("hasRole('CAREGIVER')")
    public AppointmentDto update(@AuthenticationPrincipal AuthUser user, @PathVariable Long id,
                                 @Valid @RequestBody AppointmentRequest r) {
        return service.update(user, id, r);
    }

    @DeleteMapping("/appointments/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @PreAuthorize("hasRole('CAREGIVER')")
    public void delete(@AuthenticationPrincipal AuthUser user, @PathVariable Long id) {
        service.delete(user, id);
    }
}

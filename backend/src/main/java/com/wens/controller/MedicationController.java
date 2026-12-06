package com.wens.controller;

import com.wens.dto.MedicationDtos.*;
import com.wens.security.AuthUser;
import com.wens.service.MedicationService;
import jakarta.validation.Valid;
import java.time.LocalDate;
import java.util.List;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class MedicationController {

    private final MedicationService service;

    public MedicationController(MedicationService service) {
        this.service = service;
    }

    @GetMapping("/patients/{patientId}/medications")
    public List<MedicationDto> list(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId) {
        return service.list(user, patientId);
    }

    @PostMapping("/patients/{patientId}/medications")
    @PreAuthorize("hasRole('CAREGIVER')")
    @ResponseStatus(HttpStatus.CREATED)
    public MedicationDto create(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId,
                                @Valid @RequestBody MedicationRequest r) {
        return service.create(user, patientId, r);
    }

    @PutMapping("/medications/{id}")
    @PreAuthorize("hasRole('CAREGIVER')")
    public MedicationDto update(@AuthenticationPrincipal AuthUser user, @PathVariable Long id,
                                @Valid @RequestBody MedicationRequest r) {
        return service.update(user, id, r);
    }

    @DeleteMapping("/medications/{id}")
    @PreAuthorize("hasRole('CAREGIVER')")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@AuthenticationPrincipal AuthUser user, @PathVariable Long id) {
        service.delete(user, id);
    }

    @PostMapping("/medications/{id}/schedules")
    @PreAuthorize("hasRole('CAREGIVER')")
    @ResponseStatus(HttpStatus.CREATED)
    public ScheduleDto addSchedule(@AuthenticationPrincipal AuthUser user, @PathVariable Long id,
                                   @Valid @RequestBody ScheduleRequest r) {
        return service.addSchedule(user, id, r);
    }

    @DeleteMapping("/schedules/{id}")
    @PreAuthorize("hasRole('CAREGIVER')")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteSchedule(@AuthenticationPrincipal AuthUser user, @PathVariable Long id) {
        service.deleteSchedule(user, id);
    }

    @GetMapping("/patients/{patientId}/doses")
    public List<DoseDto> doses(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId,
                               @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        return service.doses(user, patientId, date);
    }
}

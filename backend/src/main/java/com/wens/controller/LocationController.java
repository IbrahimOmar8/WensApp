package com.wens.controller;

import com.wens.dto.AlertDtos.AlertDto;
import com.wens.dto.LocationDtos.*;
import com.wens.dto.ReportDtos.AdherenceReport;
import com.wens.security.AuthUser;
import com.wens.service.LocationService;
import com.wens.service.ReportService;
import com.wens.service.SosService;
import jakarta.validation.Valid;
import java.time.Clock;
import java.time.LocalDate;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

/** Location, SOS and the adherence report (Sprint 4). */
@RestController
@RequestMapping("/api/patients/{patientId}")
public class LocationController {

    private final LocationService locations;
    private final SosService sos;
    private final ReportService reports;
    private final Clock clock;

    public LocationController(LocationService locations, SosService sos, ReportService reports, Clock clock) {
        this.locations = locations;
        this.sos = sos;
        this.reports = reports;
        this.clock = clock;
    }

    @PostMapping("/location")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    @PreAuthorize("hasRole('PATIENT')")
    public void record(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId,
                       @Valid @RequestBody LocationRequest r) {
        locations.record(user, patientId, r);
    }

    @GetMapping("/location/latest")
    @PreAuthorize("hasRole('CAREGIVER')")
    public LocationDto latest(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId) {
        return locations.latest(user, patientId);
    }

    @PostMapping("/sos")
    @ResponseStatus(HttpStatus.CREATED)
    @PreAuthorize("hasRole('PATIENT')")
    public AlertDto sos(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId,
                        @Valid @RequestBody(required = false) SosRequest r) {
        return sos.send(user, patientId, r);
    }

    /** Defaults to the last 7 days. */
    @GetMapping("/reports/adherence")
    @PreAuthorize("hasRole('CAREGIVER')")
    public AdherenceReport adherence(@AuthenticationPrincipal AuthUser user, @PathVariable Long patientId,
                                     @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
                                     @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to) {
        LocalDate end = to != null ? to : LocalDate.now(clock);
        LocalDate start = from != null ? from : end.minusDays(6);
        return reports.adherence(user, patientId, start, end);
    }
}

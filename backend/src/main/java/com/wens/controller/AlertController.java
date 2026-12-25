package com.wens.controller;

import com.wens.dto.AlertDtos.*;
import com.wens.dto.MedicationDtos.*;
import com.wens.security.AuthUser;
import com.wens.service.AlertService;
import com.wens.service.DeviceService;
import com.wens.service.DoseService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class AlertController {

    private final AlertService alerts;
    private final DoseService doses;
    private final DeviceService devices;

    public AlertController(AlertService alerts, DoseService doses, DeviceService devices) {
        this.alerts = alerts;
        this.doses = doses;
        this.devices = devices;
    }

    @PostMapping("/doses/{id}/action")
    public DoseDto doseAction(@AuthenticationPrincipal AuthUser user, @PathVariable Long id,
                              @Valid @RequestBody DoseActionRequest r) {
        return doses.act(user, id, r);
    }

    @GetMapping("/patients/{id}/alerts")
    @PreAuthorize("hasRole('CAREGIVER')")
    public List<AlertDto> list(@AuthenticationPrincipal AuthUser user, @PathVariable Long id) {
        return alerts.list(user, id);
    }

    @PostMapping("/alerts/{id}/ack")
    @PreAuthorize("hasRole('CAREGIVER')")
    public AlertDto acknowledge(@AuthenticationPrincipal AuthUser user, @PathVariable Long id) {
        return alerts.acknowledge(user, id);
    }

    @PostMapping("/devices")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void registerDevice(@AuthenticationPrincipal AuthUser user, @Valid @RequestBody DeviceRequest r) {
        devices.register(user, r);
    }

    @DeleteMapping("/devices/{token}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void unregisterDevice(@AuthenticationPrincipal AuthUser user, @PathVariable String token) {
        devices.unregister(user, token);
    }
}

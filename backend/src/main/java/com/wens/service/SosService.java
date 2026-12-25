package com.wens.service;

import com.wens.dto.AlertDtos.AlertDto;
import com.wens.dto.LocationDtos.SosRequest;
import com.wens.entity.Alert;
import com.wens.entity.AlertType;
import com.wens.entity.LocationRecord;
import com.wens.entity.PatientProfile;
import com.wens.repository.AlertRepository;
import com.wens.repository.LocationRecordRepository;
import com.wens.security.AuthUser;
import java.time.Clock;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** FR-26, FR-27: the patient asks for help. Every linked caregiver gets a high priority push. */
@Service
@Transactional
public class SosService {

    private final AccessService access;
    private final AlertRepository alerts;
    private final LocationRecordRepository locations;
    private final Notifier notifier;
    private final Clock clock;

    public SosService(AccessService access, AlertRepository alerts, LocationRecordRepository locations,
                      Notifier notifier, Clock clock) {
        this.access = access;
        this.alerts = alerts;
        this.locations = locations;
        this.notifier = notifier;
        this.clock = clock;
    }

    public AlertDto send(AuthUser patientDevice, Long patientId, SosRequest r) {
        if (patientDevice.role() != com.wens.entity.Role.PATIENT) {
            throw com.wens.exception.ApiException.forbidden("Only the patient device can do this");
        }
        PatientProfile patient = access.requireLinked(patientDevice, patientId);
        LocalDateTime now = LocalDateTime.now(clock);

        boolean hasLocation = r != null && r.latitude() != null && r.longitude() != null;
        if (hasLocation) {
            locations.save(new LocationRecord(patientId, r.latitude(), r.longitude(), r.batteryLevel(), now));
        }
        String message = "SOS from " + patient.getFullName()
                + (hasLocation ? " (" + r.latitude().toPlainString() + ", " + r.longitude().toPlainString() + ")" : "");
        Alert a = alerts.save(new Alert(patientId, null, AlertType.SOS, message, now));

        Map<String, String> data = new HashMap<>();
        data.put("type", "SOS");
        data.put("patientId", String.valueOf(patientId));
        data.put("alertId", String.valueOf(a.getId()));
        if (hasLocation) {
            data.put("lat", r.latitude().toPlainString());
            data.put("lng", r.longitude().toPlainString());
        }
        notifier.toCaregivers(patientId, "SOS", message, data, true);
        return new AlertDto(a.getId(), a.getType(), a.getStatus(), a.getMessage(), a.getCreatedAt(), a.getAcknowledgedBy());
    }
}

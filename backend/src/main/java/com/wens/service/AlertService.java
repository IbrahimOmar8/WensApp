package com.wens.service;

import com.wens.dto.AlertDtos.AlertDto;
import com.wens.entity.Alert;
import com.wens.exception.ApiException;
import com.wens.repository.AlertRepository;
import com.wens.security.AuthUser;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** FR-21: the alert inbox of the caregivers. */
@Service
@Transactional
public class AlertService {

    private final AlertRepository alerts;
    private final AccessService access;

    public AlertService(AlertRepository alerts, AccessService access) {
        this.alerts = alerts;
        this.access = access;
    }

    @Transactional(readOnly = true)
    public List<AlertDto> list(AuthUser caregiver, Long patientId) {
        access.requireCaregiver(caregiver, patientId);
        return alerts.findByPatientIdOrderByCreatedAtDescIdDesc(patientId).stream().map(this::toDto).toList();
    }

    public AlertDto acknowledge(AuthUser caregiver, Long alertId) {
        Alert a = alerts.findById(alertId).orElseThrow(() -> ApiException.notFound("Alert not found"));
        access.requireCaregiver(caregiver, a.getPatientId());
        a.acknowledge(caregiver.id());
        return toDto(a);
    }

    private AlertDto toDto(Alert a) {
        return new AlertDto(a.getId(), a.getType(), a.getStatus(), a.getMessage(), a.getCreatedAt(), a.getAcknowledgedBy());
    }
}

package com.wens.service;

import com.wens.entity.CareLink;
import com.wens.entity.PatientProfile;
import com.wens.entity.DeviceToken;
import com.wens.repository.CareLinkRepository;
import com.wens.repository.DeviceTokenRepository;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import org.springframework.stereotype.Service;

/** Finds the devices of the people around a patient and pushes a message to them. */
@Service
public class Notifier {

    private final CareLinkRepository links;
    private final DeviceTokenRepository tokens;
    private final PushService push;

    public Notifier(CareLinkRepository links, DeviceTokenRepository tokens, PushService push) {
        this.links = links;
        this.tokens = tokens;
        this.push = push;
    }

    /** Every linked caregiver. A caregiver without a token is skipped; the alert is still saved (UC-16 4a). */
    public void toCaregivers(Long patientId, String title, String body, Map<String, String> data, boolean highPriority) {
        Set<Long> users = new HashSet<>();
        for (CareLink l : links.findByPatientId(patientId)) {
            users.add(l.getCaregiverId());
        }
        send(users, title, body, data, highPriority);
    }

    /** Linked caregivers and the patient device. */
    public void toEveryone(PatientProfile patient, String title, String body, Map<String, String> data) {
        Set<Long> users = new HashSet<>();
        for (CareLink l : links.findByPatientId(patient.getId())) {
            users.add(l.getCaregiverId());
        }
        if (patient.getUserId() != null) {
            users.add(patient.getUserId());
        }
        send(users, title, body, data, false);
    }

    private void send(Set<Long> users, String title, String body, Map<String, String> data, boolean highPriority) {
        if (users.isEmpty()) {
            return;
        }
        List<String> list = tokens.findByUserIdIn(users).stream().map(DeviceToken::getFcmToken).toList();
        if (!list.isEmpty()) {
            push.send(list, title, body, data, highPriority);
        }
    }
}

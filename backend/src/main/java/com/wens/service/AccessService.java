package com.wens.service;

import com.wens.entity.PatientProfile;
import com.wens.entity.Role;
import com.wens.exception.ApiException;
import com.wens.repository.CareLinkRepository;
import com.wens.repository.PatientProfileRepository;
import com.wens.security.AuthUser;
import org.springframework.stereotype.Service;

/** FR-05: a user can reach only the patients linked to them. */
@Service
public class AccessService {

    private final PatientProfileRepository patients;
    private final CareLinkRepository links;

    public AccessService(PatientProfileRepository patients, CareLinkRepository links) {
        this.patients = patients;
        this.links = links;
    }

    /** Returns the patient if the user is linked to it, otherwise 404 (so ids of others are not revealed). */
    public PatientProfile requireLinked(AuthUser user, Long patientId) {
        PatientProfile p = patients.findById(patientId).orElseThrow(() -> ApiException.notFound("Patient not found"));
        boolean allowed = user.role() == Role.PATIENT
                ? user.id().equals(p.getUserId())
                : links.existsByPatientIdAndCaregiverId(p.getId(), user.id());
        if (!allowed) {
            throw ApiException.notFound("Patient not found");
        }
        return p;
    }

    /** Same as {@link #requireLinked} but only for caregivers. */
    public PatientProfile requireCaregiver(AuthUser user, Long patientId) {
        if (user.role() != Role.CAREGIVER) {
            throw ApiException.forbidden("Caregivers only");
        }
        return requireLinked(user, patientId);
    }
}

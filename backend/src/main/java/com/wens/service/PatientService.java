package com.wens.service;

import com.wens.dto.PatientDtos.*;
import com.wens.entity.CareLink;
import com.wens.entity.PatientProfile;
import com.wens.entity.Role;
import com.wens.exception.ApiException;
import com.wens.repository.CareLinkRepository;
import com.wens.repository.PatientProfileRepository;
import com.wens.security.AuthUser;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class PatientService {

    private static final SecureRandom RANDOM = new SecureRandom();
    private static final int CODE_HOURS = 24;

    private final PatientProfileRepository patients;
    private final CareLinkRepository links;
    private final AccessService access;

    public PatientService(PatientProfileRepository patients, CareLinkRepository links, AccessService access) {
        this.patients = patients;
        this.links = links;
        this.access = access;
    }

    public PatientDto create(AuthUser caregiver, CreatePatientRequest r) {
        PatientProfile p = new PatientProfile();
        p.setFullName(r.fullName().trim());
        p.setDateOfBirth(r.dateOfBirth());
        patients.save(p);
        links.save(new CareLink(p.getId(), caregiver.id()));
        return toDto(p);
    }

    @Transactional(readOnly = true)
    public List<PatientDto> list(AuthUser caregiver) {
        return patients.findByCaregiver(caregiver.id()).stream().map(this::toDto).toList();
    }

    /** The profile linked to a patient device, or 404 if the device is not linked yet. */
    @Transactional(readOnly = true)
    public PatientDto mine(AuthUser patientUser) {
        return patients.findByUserId(patientUser.id()).map(this::toDto)
                .orElseThrow(() -> ApiException.notFound("This account is not linked to a patient profile"));
    }

    public InviteCodeDto createInviteCode(AuthUser caregiver, Long patientId) {
        PatientProfile p = access.requireCaregiver(caregiver, patientId);
        if (p.getUserId() != null) {
            throw ApiException.conflict("A patient device is already linked");
        }
        String code;
        do {
            code = String.format("%06d", RANDOM.nextInt(1_000_000));
        } while (patients.findByInviteCode(code).isPresent());
        p.setInviteCode(code);
        p.setInviteExpiresAt(LocalDateTime.now().plusHours(CODE_HOURS));
        return new InviteCodeDto(code, p.getInviteExpiresAt());
    }

    /** UC-10. A patient account becomes the device of the profile. A caregiver account is added as another caregiver. */
    public PatientDto link(AuthUser user, String code) {
        PatientProfile p = patients.findByInviteCode(code)
                .filter(x -> x.getInviteExpiresAt() != null && x.getInviteExpiresAt().isAfter(LocalDateTime.now()))
                .orElseThrow(() -> ApiException.badRequest("The code is wrong or has expired"));

        if (user.role() == Role.PATIENT) {
            if (patients.findByUserId(user.id()).isPresent()) {
                throw ApiException.conflict("This account is already linked to a patient profile");
            }
            p.setUserId(user.id());
        } else if (!links.existsByPatientIdAndCaregiverId(p.getId(), user.id())) {
            links.save(new CareLink(p.getId(), user.id()));
        }
        p.setInviteCode(null);
        p.setInviteExpiresAt(null);
        return toDto(p);
    }

    private PatientDto toDto(PatientProfile p) {
        return new PatientDto(p.getId(), p.getFullName(), p.getUserId() != null);
    }
}

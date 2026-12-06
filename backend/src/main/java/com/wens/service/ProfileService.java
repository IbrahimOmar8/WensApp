package com.wens.service;

import com.wens.dto.PatientDtos.*;
import com.wens.entity.EmergencyContact;
import com.wens.entity.PatientProfile;
import com.wens.exception.ApiException;
import com.wens.repository.EmergencyContactRepository;
import com.wens.repository.PatientProfileRepository;
import com.wens.security.AuthUser;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional
public class ProfileService {

    public static final int MAX_CONTACTS = 5;

    private final PatientProfileRepository patients;
    private final EmergencyContactRepository contacts;
    private final AccessService access;

    public ProfileService(PatientProfileRepository patients, EmergencyContactRepository contacts, AccessService access) {
        this.patients = patients;
        this.contacts = contacts;
        this.access = access;
    }

    @Transactional(readOnly = true)
    public ProfileDto get(AuthUser user, Long patientId) {
        return toDto(access.requireLinked(user, patientId));
    }

    public ProfileDto update(AuthUser caregiver, Long patientId, UpdateProfileRequest r) {
        PatientProfile p = access.requireCaregiver(caregiver, patientId);
        p.setFullName(r.fullName().trim());
        p.setDateOfBirth(r.dateOfBirth());
        p.setGender(r.gender());
        p.setBloodType(r.bloodType());
        p.setDiagnosis(r.diagnosis());
        p.setAllergies(r.allergies());
        p.setDoctorName(r.doctorName());
        p.setDoctorPhone(r.doctorPhone());
        p.setNotes(r.notes());
        patients.save(p);
        return toDto(p);
    }

    @Transactional(readOnly = true)
    public List<ContactDto> contacts(AuthUser user, Long patientId) {
        access.requireLinked(user, patientId);
        return contacts.findByPatientIdOrderByIdAsc(patientId).stream().map(this::toDto).toList();
    }

    public ContactDto addContact(AuthUser caregiver, Long patientId, ContactRequest r) {
        access.requireCaregiver(caregiver, patientId);
        if (contacts.countByPatientId(patientId) >= MAX_CONTACTS) {
            throw ApiException.conflict("A patient can have at most " + MAX_CONTACTS + " emergency contacts");
        }
        return toDto(contacts.save(new EmergencyContact(patientId, r.name().trim(), r.phone().trim(), r.relationship())));
    }

    public void deleteContact(AuthUser caregiver, Long patientId, Long contactId) {
        access.requireCaregiver(caregiver, patientId);
        EmergencyContact c = contacts.findById(contactId)
                .filter(x -> x.getPatientId().equals(patientId))
                .orElseThrow(() -> ApiException.notFound("Contact not found"));
        contacts.delete(c);
    }

    private ProfileDto toDto(PatientProfile p) {
        return new ProfileDto(p.getId(), p.getFullName(), p.getDateOfBirth(), p.getGender(), p.getBloodType(),
                p.getDiagnosis(), p.getAllergies(), p.getDoctorName(), p.getDoctorPhone(), p.getNotes());
    }

    private ContactDto toDto(EmergencyContact c) {
        return new ContactDto(c.getId(), c.getName(), c.getPhone(), c.getRelationship());
    }
}

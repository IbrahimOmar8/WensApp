package com.wens.controller;

import com.wens.dto.PatientDtos.*;
import com.wens.security.AuthUser;
import com.wens.service.PatientService;
import com.wens.service.ProfileService;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api")
public class PatientController {

    private final PatientService patients;
    private final ProfileService profiles;

    public PatientController(PatientService patients, ProfileService profiles) {
        this.patients = patients;
        this.profiles = profiles;
    }

    @PostMapping("/patients")
    @PreAuthorize("hasRole('CAREGIVER')")
    @ResponseStatus(HttpStatus.CREATED)
    public PatientDto create(@AuthenticationPrincipal AuthUser user, @Valid @RequestBody CreatePatientRequest r) {
        return patients.create(user, r);
    }

    @GetMapping("/patients")
    @PreAuthorize("hasRole('CAREGIVER')")
    public List<PatientDto> list(@AuthenticationPrincipal AuthUser user) {
        return patients.list(user);
    }

    /** The profile linked to the signed-in patient device. */
    @GetMapping("/me/patient")
    @PreAuthorize("hasRole('PATIENT')")
    public PatientDto mine(@AuthenticationPrincipal AuthUser user) {
        return patients.mine(user);
    }

    @PostMapping("/patients/{id}/invite-code")
    @PreAuthorize("hasRole('CAREGIVER')")
    public InviteCodeDto inviteCode(@AuthenticationPrincipal AuthUser user, @PathVariable Long id) {
        return patients.createInviteCode(user, id);
    }

    @PostMapping("/link")
    public PatientDto link(@AuthenticationPrincipal AuthUser user, @Valid @RequestBody LinkRequest r) {
        return patients.link(user, r.code());
    }

    @GetMapping("/patients/{id}/profile")
    public ProfileDto profile(@AuthenticationPrincipal AuthUser user, @PathVariable Long id) {
        return profiles.get(user, id);
    }

    @PutMapping("/patients/{id}/profile")
    @PreAuthorize("hasRole('CAREGIVER')")
    public ProfileDto updateProfile(@AuthenticationPrincipal AuthUser user, @PathVariable Long id,
                                    @Valid @RequestBody UpdateProfileRequest r) {
        return profiles.update(user, id, r);
    }

    @GetMapping("/patients/{id}/contacts")
    public List<ContactDto> contacts(@AuthenticationPrincipal AuthUser user, @PathVariable Long id) {
        return profiles.contacts(user, id);
    }

    @PostMapping("/patients/{id}/contacts")
    @PreAuthorize("hasRole('CAREGIVER')")
    @ResponseStatus(HttpStatus.CREATED)
    public ContactDto addContact(@AuthenticationPrincipal AuthUser user, @PathVariable Long id,
                                 @Valid @RequestBody ContactRequest r) {
        return profiles.addContact(user, id, r);
    }

    @DeleteMapping("/patients/{id}/contacts/{contactId}")
    @PreAuthorize("hasRole('CAREGIVER')")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void deleteContact(@AuthenticationPrincipal AuthUser user, @PathVariable Long id,
                              @PathVariable Long contactId) {
        profiles.deleteContact(user, id, contactId);
    }
}

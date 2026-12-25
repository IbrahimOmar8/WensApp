package com.wens.service;

import com.wens.dto.LocationDtos.*;
import com.wens.entity.LocationRecord;
import com.wens.entity.Role;
import com.wens.exception.ApiException;
import com.wens.repository.LocationRecordRepository;
import com.wens.security.AuthUser;
import java.time.Clock;
import java.time.Duration;
import java.time.LocalDateTime;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** FR-24, FR-25: the patient device sends its position, the caregiver reads the last one. */
@Service
@Transactional
public class LocationService {

    /** BR-07 */
    public static final Duration RETENTION = Duration.ofDays(7);

    private final LocationRecordRepository records;
    private final AccessService access;
    private final Clock clock;

    public LocationService(LocationRecordRepository records, AccessService access, Clock clock) {
        this.records = records;
        this.access = access;
        this.clock = clock;
    }

    public void record(AuthUser patientDevice, Long patientId, LocationRequest r) {
        requirePatientDevice(patientDevice, patientId);
        LocalDateTime now = LocalDateTime.now(clock);
        LocalDateTime at = r.recordedAt() == null || r.recordedAt().isAfter(now) ? now : r.recordedAt();
        records.save(new LocationRecord(patientId, r.latitude(), r.longitude(), r.batteryLevel(), at));
    }

    @Transactional(readOnly = true)
    public LocationDto latest(AuthUser caregiver, Long patientId) {
        access.requireCaregiver(caregiver, patientId);
        return records.findFirstByPatientIdOrderByRecordedAtDescIdDesc(patientId)
                .map(l -> new LocationDto(l.getLatitude(), l.getLongitude(), l.getBatteryLevel(), l.getRecordedAt()))
                .orElseThrow(() -> ApiException.notFound("No location yet"));
    }

    /** @return the number of records removed */
    public int purgeOld() {
        return records.deleteOlderThan(LocalDateTime.now(clock).minus(RETENTION));
    }

    void requirePatientDevice(AuthUser user, Long patientId) {
        if (user.role() != Role.PATIENT) {
            throw ApiException.forbidden("Only the patient device can do this");
        }
        access.requireLinked(user, patientId);
    }
}

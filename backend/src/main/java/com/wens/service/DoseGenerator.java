package com.wens.service;

import com.wens.entity.DoseLog;
import com.wens.entity.Medication;
import com.wens.entity.Schedule;
import com.wens.repository.DoseLogRepository;
import com.wens.repository.MedicationRepository;
import com.wens.repository.ScheduleRepository;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.concurrent.locks.ReentrantLock;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

/**
 * Creates the dose rows of a day from the active schedules. It is called when a day is requested and by a
 * job, so it is safe to call twice: the lock and the unique constraint stop duplicates.
 * The lock is per server instance, which is enough for one backend process.
 */
@Service
public class DoseGenerator {

    private final MedicationRepository medications;
    private final ScheduleRepository schedules;
    private final DoseLogRepository doses;
    private final TransactionTemplate tx;
    private final ReentrantLock lock = new ReentrantLock();

    public DoseGenerator(MedicationRepository medications, ScheduleRepository schedules, DoseLogRepository doses,
                         TransactionTemplate tx) {
        this.medications = medications;
        this.schedules = schedules;
        this.doses = doses;
        this.tx = tx;
    }

    public void ensure(Long patientId, LocalDate day) {
        lock.lock();
        try {
            tx.executeWithoutResult(status -> generate(patientId, day));
        } finally {
            lock.unlock();
        }
    }

    private void generate(Long patientId, LocalDate day) {
        List<Medication> meds = medications.findByPatientIdAndActiveTrueOrderByNameAsc(patientId);
        if (meds.isEmpty()) {
            return;
        }
        List<Schedule> list = schedules.findByMedIdInAndActiveTrueOrderByTimeOfDayAsc(
                meds.stream().map(Medication::getId).collect(Collectors.toList()));
        for (Schedule s : list) {
            LocalDateTime at = day.atTime(s.getTimeOfDay());
            if (s.days().contains(day.getDayOfWeek()) && !doses.existsByScheduleIdAndScheduledAt(s.getId(), at)) {
                doses.save(new DoseLog(s.getId(), at));
            }
        }
    }
}

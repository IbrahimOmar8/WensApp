package com.wens.repository;

import com.wens.entity.Schedule;
import java.util.Collection;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ScheduleRepository extends JpaRepository<Schedule, Long> {
    List<Schedule> findByMedIdInAndActiveTrueOrderByTimeOfDayAsc(Collection<Long> medIds);
}

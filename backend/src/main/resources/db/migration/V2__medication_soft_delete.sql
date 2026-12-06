-- FR-12: deleting a schedule must keep the dose history, so schedules are deactivated instead of removed.
ALTER TABLE schedule ADD COLUMN is_active BOOLEAN NOT NULL DEFAULT TRUE;

-- One dose row per schedule and time.
ALTER TABLE dose_log ADD CONSTRAINT uq_dose_schedule_time UNIQUE (schedule_id, scheduled_at);

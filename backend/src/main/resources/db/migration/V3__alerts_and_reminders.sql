-- Alerts keep a readable message and the dose they belong to.
ALTER TABLE alert ADD COLUMN dose_id BIGINT NULL;
ALTER TABLE alert ADD COLUMN message VARCHAR(255) NULL;
ALTER TABLE alert ADD CONSTRAINT fk_alert_dose FOREIGN KEY (dose_id) REFERENCES dose_log (id);

-- FR-23: one reminder a day before and one an hour before, each sent once.
ALTER TABLE appointment ADD COLUMN reminded_day BOOLEAN NOT NULL DEFAULT FALSE;
ALTER TABLE appointment ADD COLUMN reminded_hour BOOLEAN NOT NULL DEFAULT FALSE;

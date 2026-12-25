package com.wens.dto;

import java.time.LocalDate;
import java.util.List;

public final class ReportDtos {
    private ReportDtos() { }

    /** Counts of the doses whose time has come. Pending doses in the future are not counted. */
    public record Counts(int taken, int skipped, int missed) {
        public int total() { return taken + skipped + missed; }

        /** Percent of doses taken, 0 when there is nothing to count. */
        public int percent() { return total() == 0 ? 0 : Math.round(taken * 100f / total()); }
    }

    public record MedicationAdherence(Long medicationId, String name, String dosage, Counts counts, int percent) { }

    public record DayAdherence(LocalDate date, Counts counts, int percent) { }

    public record AdherenceReport(String patientName, LocalDate from, LocalDate to, Counts totals, int percent,
                                  List<MedicationAdherence> medications, List<DayAdherence> days) { }
}

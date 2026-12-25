import '../../../core/error/result.dart';

class DoseCounts {
  const DoseCounts({required this.taken, required this.skipped, required this.missed});

  final int taken;
  final int skipped;
  final int missed;
}

class MedicationAdherence {
  const MedicationAdherence({required this.name, required this.dosage, required this.counts, required this.percent});

  final String name;
  final String dosage;
  final DoseCounts counts;
  final int percent;
}

class DayAdherence {
  const DayAdherence({required this.date, required this.counts, required this.percent});

  final DateTime date;
  final DoseCounts counts;
  final int percent;
}

/// FR-28: how well the patient followed the plan in a period.
class AdherenceReport {
  const AdherenceReport({
    required this.patientName,
    required this.from,
    required this.to,
    required this.totals,
    required this.percent,
    required this.medications,
    required this.days,
  });

  final String patientName;
  final DateTime from;
  final DateTime to;
  final DoseCounts totals;
  final int percent;
  final List<MedicationAdherence> medications;
  final List<DayAdherence> days;
}

abstract interface class ReportsRepository {
  Future<Result<AdherenceReport>> adherence(int patientId, {required DateTime from, required DateTime to});
}

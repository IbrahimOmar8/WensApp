/// A time of day on selected weekdays. [days] uses DateTime weekdays (1 = Monday ... 7 = Sunday).
/// An empty set means every day.
class MedSchedule {
  const MedSchedule({this.id, required this.time, this.days = const {}});

  final int? id;

  /// Format HH:mm.
  final String time;
  final Set<int> days;

  bool get everyDay => days.isEmpty || days.length == 7;
}

class Medication {
  const Medication({
    required this.id,
    required this.name,
    required this.dosage,
    this.instructions,
    this.schedules = const [],
  });

  final int id;
  final String name;
  final String dosage;
  final String? instructions;
  final List<MedSchedule> schedules;
}

enum DoseStatus { pending, taken, skipped, missed }

/// What the patient (or a caregiver) can do with a dose (FR-15, FR-16, FR-19).
enum DoseAction { taken, skipped, snooze }

/// One scheduled dose of a day (FR-13).
class Dose {
  const Dose({
    required this.id,
    required this.medicationName,
    required this.dosage,
    required this.scheduledAt,
    required this.status,
  });

  final int id;
  final String medicationName;
  final String dosage;
  final DateTime scheduledAt;
  final DoseStatus status;
}

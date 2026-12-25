import 'package:wens_mobile/core/error/failure.dart';
import 'package:wens_mobile/core/error/result.dart';
import 'package:wens_mobile/features/medications/domain/entities/medication.dart';
import 'package:wens_mobile/features/medications/domain/repositories/medications_repository.dart';

/// In-memory medicines repository for widget tests.
class FakeMedicationsRepository implements MedicationsRepository {
  FakeMedicationsRepository({List<Medication>? medications, List<Dose>? doses})
      : medications = medications ?? [],
        todayDoses = doses ?? [];

  final List<Medication> medications;
  final List<Dose> todayDoses;
  int _nextId = 500;

  /// Every action received, in order.
  final List<(int, DoseAction)> actions = [];

  /// When set, [act] fails with it.
  Failure? actFailure;

  @override
  Future<Result<List<Medication>>> list(int patientId) async => Ok(List.of(medications));

  @override
  Future<Result<Medication>> create(int patientId,
      {required String name, required String dosage, String? instructions, List<MedSchedule> schedules = const []}) async {
    final m = Medication(
      id: _nextId++,
      name: name,
      dosage: dosage,
      instructions: instructions,
      schedules: [for (final s in schedules) MedSchedule(id: _nextId++, time: s.time, days: s.days)],
    );
    medications.add(m);
    return Ok(m);
  }

  @override
  Future<Result<Medication>> update(int medicationId,
      {required String name, required String dosage, String? instructions}) async {
    final i = medications.indexWhere((m) => m.id == medicationId);
    final m = Medication(id: medicationId, name: name, dosage: dosage, instructions: instructions, schedules: medications[i].schedules);
    medications[i] = m;
    return Ok(m);
  }

  @override
  Future<Result<void>> delete(int medicationId) async {
    medications.removeWhere((m) => m.id == medicationId);
    return const Ok(null);
  }

  @override
  Future<Result<MedSchedule>> addSchedule(int medicationId, MedSchedule schedule) async {
    final i = medications.indexWhere((m) => m.id == medicationId);
    final added = MedSchedule(id: _nextId++, time: schedule.time, days: schedule.days);
    final m = medications[i];
    medications[i] = Medication(
      id: m.id,
      name: m.name,
      dosage: m.dosage,
      instructions: m.instructions,
      schedules: [...m.schedules, added],
    );
    return Ok(added);
  }

  @override
  Future<Result<void>> deleteSchedule(int scheduleId) async => const Ok(null);

  @override
  Future<Result<List<Dose>>> doses(int patientId, {DateTime? date}) async => Ok(List.of(todayDoses));

  @override
  Future<Result<Dose>> act(int doseId, DoseAction action, {DateTime? actionAt}) async {
    final f = actFailure;
    if (f != null) return Err(f);
    actions.add((doseId, action));
    final i = todayDoses.indexWhere((d) => d.id == doseId);
    final old = todayDoses[i];
    final status = switch (action) {
      DoseAction.taken => DoseStatus.taken,
      DoseAction.skipped => DoseStatus.skipped,
      DoseAction.snooze => old.status,
    };
    final updated = Dose(id: old.id, medicationName: old.medicationName, dosage: old.dosage, scheduledAt: old.scheduledAt, status: status);
    todayDoses[i] = updated;
    return Ok(updated);
  }
}

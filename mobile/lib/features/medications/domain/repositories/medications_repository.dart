import '../../../../core/error/result.dart';
import '../entities/medication.dart';

abstract interface class MedicationsRepository {
  Future<Result<List<Medication>>> list(int patientId);

  /// Creates a medicine with its first schedules.
  Future<Result<Medication>> create(
    int patientId, {
    required String name,
    required String dosage,
    String? instructions,
    List<MedSchedule> schedules = const [],
  });

  Future<Result<Medication>> update(
    int medicationId, {
    required String name,
    required String dosage,
    String? instructions,
  });

  /// Past doses stay in the history (FR-12).
  Future<Result<void>> delete(int medicationId);

  Future<Result<MedSchedule>> addSchedule(int medicationId, MedSchedule schedule);

  Future<Result<void>> deleteSchedule(int scheduleId);

  /// Doses of one day, sorted by time. [date] defaults to today on the server.
  Future<Result<List<Dose>>> doses(int patientId, {DateTime? date});

  /// Records an action. [actionAt] is the phone time, so an action taken offline keeps its real time.
  Future<Result<Dose>> act(int doseId, DoseAction action, {DateTime? actionAt});
}

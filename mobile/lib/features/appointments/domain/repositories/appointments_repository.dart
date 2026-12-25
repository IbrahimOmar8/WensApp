import '../../../../core/error/result.dart';
import '../entities/appointment.dart';

abstract interface class AppointmentsRepository {
  /// From now on, soonest first.
  Future<Result<List<Appointment>>> upcoming(int patientId);

  Future<Result<Appointment>> create(int patientId, {required String title, required DateTime dateTime, String? place});

  Future<Result<void>> delete(int appointmentId);
}

import 'package:wens_mobile/core/error/result.dart';
import 'package:wens_mobile/features/alerts/domain/entities/alert.dart';
import 'package:wens_mobile/features/alerts/domain/repositories/alerts_repository.dart';
import 'package:wens_mobile/features/appointments/domain/entities/appointment.dart';
import 'package:wens_mobile/features/appointments/domain/repositories/appointments_repository.dart';

class FakeAlertsRepository implements AlertsRepository {
  FakeAlertsRepository(this.alerts);

  final List<Alert> alerts;
  final List<int> acknowledged = [];

  @override
  Future<Result<List<Alert>>> list(int patientId) async => Ok(List.of(alerts));

  @override
  Future<Result<Alert>> acknowledge(int alertId) async {
    acknowledged.add(alertId);
    final i = alerts.indexWhere((a) => a.id == alertId);
    final a = alerts[i];
    alerts[i] = Alert(id: a.id, type: a.type, acknowledged: true, message: a.message, createdAt: a.createdAt);
    return Ok(alerts[i]);
  }
}

class FakeAppointmentsRepository implements AppointmentsRepository {
  FakeAppointmentsRepository([List<Appointment>? items]) : items = items ?? [];

  final List<Appointment> items;

  @override
  Future<Result<List<Appointment>>> upcoming(int patientId) async => Ok(List.of(items));

  @override
  Future<Result<Appointment>> create(int patientId, {required String title, required DateTime dateTime, String? place}) async {
    final a = Appointment(id: 100 + items.length, title: title, dateTime: dateTime, place: place);
    items.add(a);
    return Ok(a);
  }

  @override
  Future<Result<void>> delete(int appointmentId) async {
    items.removeWhere((a) => a.id == appointmentId);
    return const Ok(null);
  }
}

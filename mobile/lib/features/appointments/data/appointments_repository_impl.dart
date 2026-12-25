import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/network/dio_error_mapper.dart';
import '../domain/entities/appointment.dart';
import '../domain/repositories/appointments_repository.dart';

Appointment appointmentFromJson(Map<String, dynamic> j) => Appointment(
      id: (j['id'] as num).toInt(),
      title: j['title'] as String,
      dateTime: DateTime.parse(j['dateTime'] as String),
      place: j['place'] as String?,
      notes: j['notes'] as String?,
    );

/// The server stores local time without an offset.
String localIso(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}'
    'T${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

class AppointmentsRepositoryImpl implements AppointmentsRepository {
  AppointmentsRepositoryImpl(this._dio);

  final Dio _dio;

  Future<Result<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return Ok(await call());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on Object catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<Appointment>>> upcoming(int patientId) => _guard(() async {
        final r = await _dio.get<List<dynamic>>('/api/patients/$patientId/appointments');
        return r.data!.map((e) => appointmentFromJson(e as Map<String, dynamic>)).toList();
      });

  @override
  Future<Result<Appointment>> create(int patientId, {required String title, required DateTime dateTime, String? place}) =>
      _guard(() async {
        final r = await _dio.post<Map<String, dynamic>>('/api/patients/$patientId/appointments', data: {
          'title': title,
          'dateTime': localIso(dateTime),
          if (place != null && place.isNotEmpty) 'place': place,
        });
        return appointmentFromJson(r.data!);
      });

  @override
  Future<Result<void>> delete(int appointmentId) => _guard(() => _dio.delete<void>('/api/appointments/$appointmentId'));
}

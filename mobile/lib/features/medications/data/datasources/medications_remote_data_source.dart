import 'package:dio/dio.dart';

import '../../domain/entities/medication.dart';

const _dayNames = ['MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY'];

MedSchedule scheduleFromJson(Map<String, dynamic> j) => MedSchedule(
      id: (j['id'] as num).toInt(),
      // The server sends HH:mm:ss.
      time: (j['timeOfDay'] as String).substring(0, 5),
      days: {for (final d in (j['daysOfWeek'] as List<dynamic>? ?? const [])) _dayNames.indexOf(d as String) + 1}
        ..remove(0),
    );

Map<String, dynamic> scheduleToJson(MedSchedule s) => {
      'timeOfDay': s.time,
      if (!s.everyDay) 'daysOfWeek': [for (final d in (s.days.toList()..sort())) _dayNames[d - 1]],
    };

Medication medicationFromJson(Map<String, dynamic> j) => Medication(
      id: (j['id'] as num).toInt(),
      name: j['name'] as String,
      dosage: j['dosage'] as String,
      instructions: j['instructions'] as String?,
      schedules: [for (final s in (j['schedules'] as List<dynamic>? ?? const [])) scheduleFromJson(s as Map<String, dynamic>)],
    );

Dose doseFromJson(Map<String, dynamic> j) => Dose(
      id: (j['id'] as num).toInt(),
      medicationName: j['medicationName'] as String,
      dosage: j['dosage'] as String,
      scheduledAt: DateTime.parse(j['scheduledAt'] as String),
      status: DoseStatus.values.byName((j['status'] as String).toLowerCase()),
    );

/// Talks to the backend. It throws [DioException]; the repository converts it to a Failure.
class MedicationsRemoteDataSource {
  MedicationsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Medication>> list(int patientId) async {
    final r = await _dio.get<List<dynamic>>('/api/patients/$patientId/medications');
    return r.data!.map((e) => medicationFromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Medication> create(
    int patientId, {
    required String name,
    required String dosage,
    String? instructions,
    List<MedSchedule> schedules = const [],
  }) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/patients/$patientId/medications', data: {
      'name': name,
      'dosage': dosage,
      if (instructions != null && instructions.isNotEmpty) 'instructions': instructions,
      'schedules': schedules.map(scheduleToJson).toList(),
    });
    return medicationFromJson(r.data!);
  }

  Future<Medication> update(int id, {required String name, required String dosage, String? instructions}) async {
    final r = await _dio.put<Map<String, dynamic>>('/api/medications/$id', data: {
      'name': name,
      'dosage': dosage,
      'instructions': (instructions == null || instructions.isEmpty) ? null : instructions,
    });
    return medicationFromJson(r.data!);
  }

  Future<void> delete(int id) async {
    await _dio.delete<void>('/api/medications/$id');
  }

  Future<MedSchedule> addSchedule(int medicationId, MedSchedule schedule) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/api/medications/$medicationId/schedules',
      data: scheduleToJson(schedule),
    );
    return scheduleFromJson(r.data!);
  }

  Future<void> deleteSchedule(int scheduleId) async {
    await _dio.delete<void>('/api/schedules/$scheduleId');
  }

  Future<List<Dose>> doses(int patientId, {DateTime? date}) async {
    final r = await _dio.get<List<dynamic>>(
      '/api/patients/$patientId/doses',
      queryParameters: {
        if (date != null)
          'date': '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      },
    );
    return r.data!.map((e) => doseFromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Dose> act(int doseId, DoseAction action, {DateTime? actionAt}) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/doses/$doseId/action', data: {
      'action': action.name.toUpperCase(),
      if (actionAt != null) 'actionAt': _localIso(actionAt),
    });
    return doseFromJson(r.data!);
  }
}

String _localIso(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}'
    'T${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

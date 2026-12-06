import 'package:dio/dio.dart';

import '../../domain/entities/patient.dart';
import '../models/patient_models.dart';

/// Talks to the backend. It throws [DioException]; the repository converts it to a Failure.
class PatientsRemoteDataSource {
  PatientsRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Patient>> listPatients() async {
    final r = await _dio.get<List<dynamic>>('/api/patients');
    return r.data!.map((e) => patientFromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Patient> createPatient(String fullName) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/patients', data: {'fullName': fullName});
    return patientFromJson(r.data!);
  }

  /// Returns null when the device is not linked (the backend answers 404).
  Future<Patient?> myPatient() async {
    try {
      final r = await _dio.get<Map<String, dynamic>>('/api/me/patient');
      return patientFromJson(r.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      rethrow;
    }
  }

  Future<InviteCode> createInviteCode(int patientId) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/patients/$patientId/invite-code');
    return inviteCodeFromJson(r.data!);
  }

  Future<Patient> link(String code) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/link', data: {'code': code});
    return patientFromJson(r.data!);
  }

  Future<PatientProfile> getProfile(int patientId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/patients/$patientId/profile');
    return profileFromJson(r.data!);
  }

  Future<PatientProfile> updateProfile(PatientProfile profile) async {
    final r = await _dio.put<Map<String, dynamic>>(
      '/api/patients/${profile.id}/profile',
      data: profileToJson(profile),
    );
    return profileFromJson(r.data!);
  }

  Future<List<EmergencyContact>> contacts(int patientId) async {
    final r = await _dio.get<List<dynamic>>('/api/patients/$patientId/contacts');
    return r.data!.map((e) => contactFromJson(e as Map<String, dynamic>)).toList();
  }

  Future<EmergencyContact> addContact(int patientId,
      {required String name, required String phone, String? relationship}) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/api/patients/$patientId/contacts',
      data: {
        'name': name,
        'phone': phone,
        if (relationship != null && relationship.isNotEmpty) 'relationship': relationship,
      },
    );
    return contactFromJson(r.data!);
  }

  Future<void> deleteContact(int patientId, int contactId) async {
    await _dio.delete<void>('/api/patients/$patientId/contacts/$contactId');
  }
}

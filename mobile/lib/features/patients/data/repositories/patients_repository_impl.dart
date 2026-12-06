import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_error_mapper.dart';
import '../../domain/entities/patient.dart';
import '../../domain/repositories/patients_repository.dart';
import '../datasources/patients_remote_data_source.dart';

class PatientsRepositoryImpl implements PatientsRepository {
  PatientsRepositoryImpl(this.remote);

  final PatientsRemoteDataSource remote;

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
  Future<Result<List<Patient>>> listPatients() => _guard(remote.listPatients);

  @override
  Future<Result<Patient>> createPatient(String fullName) => _guard(() => remote.createPatient(fullName));

  @override
  Future<Result<Patient?>> myPatient() => _guard(remote.myPatient);

  @override
  Future<Result<InviteCode>> createInviteCode(int patientId) => _guard(() => remote.createInviteCode(patientId));

  @override
  Future<Result<Patient>> link(String code) => _guard(() => remote.link(code));

  @override
  Future<Result<PatientProfile>> getProfile(int patientId) => _guard(() => remote.getProfile(patientId));

  @override
  Future<Result<PatientProfile>> updateProfile(PatientProfile profile) => _guard(() => remote.updateProfile(profile));

  @override
  Future<Result<List<EmergencyContact>>> contacts(int patientId) => _guard(() => remote.contacts(patientId));

  @override
  Future<Result<EmergencyContact>> addContact(int patientId,
          {required String name, required String phone, String? relationship}) =>
      _guard(() => remote.addContact(patientId, name: name, phone: phone, relationship: relationship));

  @override
  Future<Result<void>> deleteContact(int patientId, int contactId) =>
      _guard(() => remote.deleteContact(patientId, contactId));
}

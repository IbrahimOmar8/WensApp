import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_error_mapper.dart';
import '../../domain/entities/medication.dart';
import '../../domain/repositories/medications_repository.dart';
import '../datasources/medications_remote_data_source.dart';

class MedicationsRepositoryImpl implements MedicationsRepository {
  MedicationsRepositoryImpl(this.remote);

  final MedicationsRemoteDataSource remote;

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
  Future<Result<List<Medication>>> list(int patientId) => _guard(() => remote.list(patientId));

  @override
  Future<Result<Medication>> create(int patientId,
          {required String name, required String dosage, String? instructions, List<MedSchedule> schedules = const []}) =>
      _guard(() => remote.create(patientId, name: name, dosage: dosage, instructions: instructions, schedules: schedules));

  @override
  Future<Result<Medication>> update(int medicationId,
          {required String name, required String dosage, String? instructions}) =>
      _guard(() => remote.update(medicationId, name: name, dosage: dosage, instructions: instructions));

  @override
  Future<Result<void>> delete(int medicationId) => _guard(() => remote.delete(medicationId));

  @override
  Future<Result<MedSchedule>> addSchedule(int medicationId, MedSchedule schedule) =>
      _guard(() => remote.addSchedule(medicationId, schedule));

  @override
  Future<Result<void>> deleteSchedule(int scheduleId) => _guard(() => remote.deleteSchedule(scheduleId));

  @override
  Future<Result<List<Dose>>> doses(int patientId, {DateTime? date}) =>
      _guard(() => remote.doses(patientId, date: date));

  @override
  Future<Result<Dose>> act(int doseId, DoseAction action, {DateTime? actionAt}) =>
      _guard(() => remote.act(doseId, action, actionAt: actionAt));
}

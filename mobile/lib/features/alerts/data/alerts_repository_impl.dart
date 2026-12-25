import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/network/dio_error_mapper.dart';
import '../domain/entities/alert.dart';
import '../domain/repositories/alerts_repository.dart';

Alert alertFromJson(Map<String, dynamic> j) => Alert(
      id: (j['id'] as num).toInt(),
      type: (j['type'] as String) == 'SOS' ? AlertType.sos : AlertType.missedDose,
      acknowledged: j['status'] == 'ACKNOWLEDGED',
      message: (j['message'] as String?) ?? '',
      createdAt: DateTime.parse(j['createdAt'] as String),
    );

class AlertsRepositoryImpl implements AlertsRepository {
  AlertsRepositoryImpl(this._dio);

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
  Future<Result<List<Alert>>> list(int patientId) => _guard(() async {
        final r = await _dio.get<List<dynamic>>('/api/patients/$patientId/alerts');
        return r.data!.map((e) => alertFromJson(e as Map<String, dynamic>)).toList();
      });

  @override
  Future<Result<Alert>> acknowledge(int alertId) => _guard(() async {
        final r = await _dio.post<Map<String, dynamic>>('/api/alerts/$alertId/ack');
        return alertFromJson(r.data!);
      });
}

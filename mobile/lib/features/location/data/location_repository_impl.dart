import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/network/dio_error_mapper.dart';
import '../domain/location.dart';

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(this._dio);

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

  Map<String, dynamic> _body(GeoPoint p) => {
        'latitude': p.latitude,
        'longitude': p.longitude,
        if (p.batteryLevel != null) 'batteryLevel': p.batteryLevel,
      };

  @override
  Future<Result<void>> send(int patientId, GeoPoint point) =>
      _guard(() => _dio.post<void>('/api/patients/$patientId/location', data: _body(point)));

  @override
  Future<Result<GeoPoint?>> latest(int patientId) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>('/api/patients/$patientId/location/latest');
      final j = r.data!;
      return Ok(GeoPoint(
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        batteryLevel: (j['batteryLevel'] as num?)?.toInt(),
        recordedAt: DateTime.parse(j['recordedAt'] as String),
      ));
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return const Ok(null);
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void>> sos(int patientId, GeoPoint? point) =>
      _guard(() => _dio.post<void>('/api/patients/$patientId/sos', data: point == null ? <String, dynamic>{} : _body(point)));
}

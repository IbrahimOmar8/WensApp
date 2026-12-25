import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/network/dio_error_mapper.dart';
import '../domain/push.dart';

class DevicesRepositoryImpl implements DevicesRepository {
  DevicesRepositoryImpl(this._dio);

  final Dio _dio;

  Future<Result<void>> _guard(Future<void> Function() call) async {
    try {
      await call();
      return const Ok(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on Object catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> register(String fcmToken) =>
      _guard(() => _dio.post<void>('/api/devices', data: {'fcmToken': fcmToken, 'platform': 'ANDROID'}));

  @override
  Future<Result<void>> unregister(String fcmToken) =>
      _guard(() => _dio.delete<void>('/api/devices/${Uri.encodeComponent(fcmToken)}'));
}

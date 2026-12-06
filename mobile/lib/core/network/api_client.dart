import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/session_storage.dart';

/// Builds the single Dio instance used by every remote data source.
/// [onUnauthorized] is called when the server answers 401 to a request that carried a token.
Dio createApiClient({
  required AppConfig config,
  required SessionStorage storage,
  required void Function() onUnauthorized,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      contentType: Headers.jsonContentType,
    ),
  );
  dio.interceptors.add(_AuthInterceptor(storage, onUnauthorized));
  return dio;
}

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._storage, this._onUnauthorized);

  final SessionStorage _storage;
  final void Function() _onUnauthorized;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.readToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final hadToken = err.requestOptions.headers.containsKey('Authorization');
    if (err.response?.statusCode == 401 && hadToken) {
      await _storage.clear();
      _onUnauthorized();
    }
    handler.next(err);
  }
}

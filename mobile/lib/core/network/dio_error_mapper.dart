import 'package:dio/dio.dart';

import '../error/failure.dart';

/// Converts a Dio exception to a [Failure]. Used by the repositories.
Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return NetworkFailure(e.message);
    case DioExceptionType.badResponse:
      final code = e.response?.statusCode ?? 0;
      final detail = 'HTTP $code';
      return switch (code) {
        400 || 422 => ValidationFailure(detail),
        401 => UnauthorizedFailure(detail),
        403 => ForbiddenFailure(detail),
        409 => ConflictFailure(detail),
        _ => ServerFailure(detail),
      };
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return ServerFailure(e.message);
  }
}

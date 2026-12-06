import 'package:dio/dio.dart';

import '../models/auth_user_model.dart';

/// Talks to the backend. It throws [DioException]; the repository converts it to a Failure.
abstract interface class AuthRemoteDataSource {
  Future<AuthResponseModel> login({required String email, required String password});

  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required String role,
  });
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AuthResponseModel> login({required String email, required String password}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/login',
      data: {'email': email, 'password': password},
    );
    return AuthResponseModel.fromJson(response.data!);
  }

  @override
  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required String role,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/register',
      data: {
        'fullName': fullName,
        'email': email,
        'password': password,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
        'role': role,
      },
    );
    return AuthResponseModel.fromJson(response.data!);
  }
}

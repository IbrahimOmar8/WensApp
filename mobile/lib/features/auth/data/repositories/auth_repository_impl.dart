import 'package:dio/dio.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/network/dio_error_mapper.dart';
import '../../../../core/storage/session_storage.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.remote, required this.storage});

  final AuthRemoteDataSource remote;
  final SessionStorage storage;

  @override
  Future<AuthUser?> restoreSession() async {
    final session = await storage.read();
    if (session == null) return null;
    try {
      return AuthUserModel.fromJson(session.user).toEntity();
    } on Object {
      await storage.clear();
      return null;
    }
  }

  @override
  Future<Result<AuthUser>> login({required String email, required String password}) {
    return _authenticate(() => remote.login(email: email, password: password));
  }

  @override
  Future<Result<AuthUser>> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required UserRole role,
  }) {
    return _authenticate(
      () => remote.register(
        fullName: fullName,
        email: email,
        password: password,
        phone: phone,
        role: role == UserRole.patient ? 'PATIENT' : 'CAREGIVER',
      ),
    );
  }

  @override
  Future<void> logout() => storage.clear();

  Future<Result<AuthUser>> _authenticate(Future<AuthResponseModel> Function() call) async {
    try {
      final response = await call();
      await storage.save(StoredSession(token: response.token, user: response.userJson));
      return Ok(response.user.toEntity());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on Object catch (e) {
      // The body did not have the expected shape.
      return Err(ServerFailure(e.toString()));
    }
  }
}

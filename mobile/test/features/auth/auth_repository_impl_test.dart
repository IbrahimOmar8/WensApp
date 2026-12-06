import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wens_mobile/core/error/failure.dart';
import 'package:wens_mobile/core/error/result.dart';
import 'package:wens_mobile/core/storage/session_storage.dart';
import 'package:wens_mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:wens_mobile/features/auth/data/models/auth_user_model.dart';
import 'package:wens_mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:wens_mobile/features/auth/domain/entities/auth_user.dart';

class _FakeRemote implements AuthRemoteDataSource {
  _FakeRemote({this.response, this.error});

  final AuthResponseModel? response;
  final DioException? error;

  @override
  Future<AuthResponseModel> login({required String email, required String password}) async {
    if (error != null) throw error!;
    return response!;
  }

  @override
  Future<AuthResponseModel> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required String role,
  }) => login(email: email, password: password);
}

DioException _badResponse(int code) {
  final options = RequestOptions(path: '/api/auth/login');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(requestOptions: options, statusCode: code),
  );
}

void main() {
  final okResponse = AuthResponseModel.fromJson({
    'token': 'jwt-token',
    'user': {'id': 7, 'fullName': 'Sara Ali', 'email': 'sara@example.com', 'role': 'CAREGIVER'},
  });

  test('login saves the session and returns the user', () async {
    final storage = InMemorySessionStorage();
    final repo = AuthRepositoryImpl(remote: _FakeRemote(response: okResponse), storage: storage);

    final result = await repo.login(email: 'sara@example.com', password: 'password123');

    final user = (result as Ok<AuthUser>).value;
    expect(user.id, 7);
    expect(user.role, UserRole.caregiver);
    expect(await storage.readToken(), 'jwt-token');
  });

  test('restoreSession returns the saved user and null after logout', () async {
    final storage = InMemorySessionStorage();
    final repo = AuthRepositoryImpl(remote: _FakeRemote(response: okResponse), storage: storage);
    await repo.login(email: 'a@b.com', password: 'password123');

    expect((await repo.restoreSession())?.fullName, 'Sara Ali');

    await repo.logout();
    expect(await repo.restoreSession(), isNull);
  });

  test('HTTP errors are mapped to failures', () async {
    final cases = <int, Type>{
      401: UnauthorizedFailure,
      409: ConflictFailure,
      422: ValidationFailure,
      500: ServerFailure,
    };
    for (final entry in cases.entries) {
      final repo = AuthRepositoryImpl(
        remote: _FakeRemote(error: _badResponse(entry.key)),
        storage: InMemorySessionStorage(),
      );
      final result = await repo.login(email: 'a@b.com', password: 'x');
      expect((result as Err<AuthUser>).failure.runtimeType, entry.value, reason: 'HTTP ${entry.key}');
    }
  });

  test('a connection error becomes a NetworkFailure and nothing is saved', () async {
    final storage = InMemorySessionStorage();
    final repo = AuthRepositoryImpl(
      remote: _FakeRemote(
        error: DioException(
          requestOptions: RequestOptions(path: '/'),
          type: DioExceptionType.connectionError,
        ),
      ),
      storage: storage,
    );

    final result = await repo.login(email: 'a@b.com', password: 'x');

    expect((result as Err<AuthUser>).failure, isA<NetworkFailure>());
    expect(await storage.read(), isNull);
  });

  test('a response with the wrong shape becomes a ServerFailure', () async {
    final repo = AuthRepositoryImpl(
      remote: _FakeRemote(response: AuthResponseModel(token: 't', userJson: const {'id': 'not a number'})),
      storage: InMemorySessionStorage(),
    );

    final result = await repo.login(email: 'a@b.com', password: 'x');

    expect((result as Err<AuthUser>).failure, isA<ServerFailure>());
  });
}

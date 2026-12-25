import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../../../core/providers.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../push/presentation/providers/push_providers.dart';

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSourceImpl(ref.watch(dioProvider)),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    remote: ref.watch(authRemoteDataSourceProvider),
    storage: ref.watch(sessionStorageProvider),
  ),
);

/// Holds the logged-in user. The state is loading while the saved session is restored,
/// then data(null) when nobody is logged in.
final authControllerProvider = AsyncNotifierProvider<AuthController, AuthUser?>(AuthController.new);

class AuthController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    final subscription = ref.watch(sessionEventsProvider).onExpired.listen((_) {
      state = const AsyncData(null);
    });
    ref.onDispose(subscription.cancel);
    return ref.read(authRepositoryProvider).restoreSession();
  }

  Future<Result<AuthUser>> login({required String email, required String password}) async {
    final result = await ref.read(authRepositoryProvider).login(email: email, password: password);
    _applyResult(result);
    return result;
  }

  Future<Result<AuthUser>> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required UserRole role,
  }) async {
    final result = await ref.read(authRepositoryProvider).register(
          fullName: fullName,
          email: email,
          password: password,
          phone: phone,
          role: role,
        );
    _applyResult(result);
    return result;
  }

  Future<void> logout() async {
    // Remove this phone from the server first, while the session is still valid, so the next
    // person who logs in here does not receive the alerts of this user.
    final token = ref.read(pushTokenHolderProvider).value;
    if (token != null) {
      await ref.read(devicesRepositoryProvider).unregister(token);
      ref.read(pushTokenHolderProvider).value = null;
    }
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }

  void _applyResult(Result<AuthUser> result) {
    if (result case Ok<AuthUser>(:final value)) {
      state = AsyncData(value);
    }
  }
}

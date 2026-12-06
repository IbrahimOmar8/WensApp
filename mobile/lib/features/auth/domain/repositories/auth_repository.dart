import '../../../../core/error/result.dart';
import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  /// Returns the user saved on this device, or null when nobody is logged in.
  Future<AuthUser?> restoreSession();

  Future<Result<AuthUser>> login({required String email, required String password});

  /// Creates an account with the given role and logs it in.
  Future<Result<AuthUser>> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required UserRole role,
  });

  Future<void> logout();
}

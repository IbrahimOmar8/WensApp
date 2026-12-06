import '../../../../core/error/result.dart';
import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  /// Returns the user saved on this device, or null when nobody is logged in.
  Future<AuthUser?> restoreSession();

  Future<Result<AuthUser>> login({required String email, required String password});

  /// Creates a caregiver account and logs it in.
  Future<Result<AuthUser>> registerCaregiver({
    required String fullName,
    required String email,
    required String password,
    String? phone,
  });

  Future<void> logout();
}

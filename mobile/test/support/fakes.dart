import 'package:wens_mobile/core/error/failure.dart';
import 'package:wens_mobile/core/error/result.dart';
import 'package:wens_mobile/features/auth/domain/entities/auth_user.dart';
import 'package:wens_mobile/features/auth/domain/repositories/auth_repository.dart';

const caregiverUser = AuthUser(id: 1, fullName: 'Sara Ali', email: 'sara@example.com', role: UserRole.caregiver);
const patientUser = AuthUser(id: 2, fullName: 'Hassan Ali', email: 'hassan@example.com', role: UserRole.patient);

/// Repository used by widget tests. It accepts one email and password pair.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.savedUser});

  AuthUser? savedUser;
  int loginCalls = 0;

  @override
  Future<AuthUser?> restoreSession() async => savedUser;

  @override
  Future<Result<AuthUser>> login({required String email, required String password}) async {
    loginCalls++;
    if (email == 'sara@example.com' && password == 'password123') {
      savedUser = caregiverUser;
      return const Ok(caregiverUser);
    }
    return const Err(UnauthorizedFailure());
  }

  @override
  Future<Result<AuthUser>> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    required UserRole role,
  }) async => Ok(role == UserRole.patient ? patientUser : caregiverUser);

  @override
  Future<void> logout() async => savedUser = null;
}

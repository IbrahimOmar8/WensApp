import '../../domain/entities/auth_user.dart';

/// JSON shape of the user returned by the API:
/// { "id": 1, "fullName": "...", "email": "...", "role": "CAREGIVER" }
class AuthUserModel {
  const AuthUserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) => AuthUserModel(
        id: (json['id'] as num).toInt(),
        fullName: json['fullName'] as String,
        email: json['email'] as String,
        role: json['role'] as String,
      );

  final int id;
  final String fullName;
  final String email;
  final String role;

  AuthUser toEntity() => AuthUser(
        id: id,
        fullName: fullName,
        email: email,
        role: role.toUpperCase() == 'PATIENT' ? UserRole.patient : UserRole.caregiver,
      );
}

/// Response of POST /api/auth/login and /api/auth/register:
/// { "token": "...", "user": { ... } }
class AuthResponseModel {
  const AuthResponseModel({required this.token, required this.userJson});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) => AuthResponseModel(
        token: json['token'] as String,
        userJson: json['user'] as Map<String, dynamic>,
      );

  final String token;

  /// Kept as raw JSON so it can be stored on the device and parsed again later.
  final Map<String, dynamic> userJson;

  AuthUserModel get user => AuthUserModel.fromJson(userJson);
}

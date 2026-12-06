import '../../../../core/error/result.dart';
import '../entities/patient.dart';

abstract interface class PatientsRepository {
  Future<Result<List<Patient>>> listPatients();

  Future<Result<Patient>> createPatient(String fullName);

  /// The profile linked to this device, or null when the device is not linked yet.
  Future<Result<Patient?>> myPatient();

  Future<Result<InviteCode>> createInviteCode(int patientId);

  /// Links this account with the patient profile that owns [code].
  Future<Result<Patient>> link(String code);

  Future<Result<PatientProfile>> getProfile(int patientId);

  Future<Result<PatientProfile>> updateProfile(PatientProfile profile);

  Future<Result<List<EmergencyContact>>> contacts(int patientId);

  Future<Result<EmergencyContact>> addContact(
    int patientId, {
    required String name,
    required String phone,
    String? relationship,
  });

  Future<Result<void>> deleteContact(int patientId, int contactId);
}

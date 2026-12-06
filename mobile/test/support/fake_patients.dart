import 'package:wens_mobile/core/error/failure.dart';
import 'package:wens_mobile/core/error/result.dart';
import 'package:wens_mobile/features/patients/domain/entities/patient.dart';
import 'package:wens_mobile/features/patients/domain/repositories/patients_repository.dart';

/// In-memory patients repository for widget tests. The valid invitation code is 123456.
class FakePatientsRepository implements PatientsRepository {
  FakePatientsRepository({List<Patient>? patients, this.myLinked}) : patients = patients ?? [];

  final List<Patient> patients;
  Patient? myLinked;
  final List<EmergencyContact> _contacts = [];
  int _nextId = 100;
  int linkCalls = 0;

  @override
  Future<Result<List<Patient>>> listPatients() async => Ok(List.of(patients));

  @override
  Future<Result<Patient>> createPatient(String fullName) async {
    final p = Patient(id: _nextId++, fullName: fullName, linked: false);
    patients.add(p);
    return Ok(p);
  }

  @override
  Future<Result<Patient?>> myPatient() async => Ok(myLinked);

  @override
  Future<Result<InviteCode>> createInviteCode(int patientId) async =>
      Ok(InviteCode(code: '123456', expiresAt: DateTime(2030)));

  @override
  Future<Result<Patient>> link(String code) async {
    linkCalls++;
    if (code != '123456') return const Err(ValidationFailure());
    myLinked = const Patient(id: 1, fullName: 'Hassan Ali', linked: true);
    return Ok(myLinked!);
  }

  @override
  Future<Result<PatientProfile>> getProfile(int patientId) async =>
      Ok(PatientProfile(id: patientId, fullName: patients.firstWhere((p) => p.id == patientId).fullName));

  @override
  Future<Result<PatientProfile>> updateProfile(PatientProfile profile) async => Ok(profile);

  @override
  Future<Result<List<EmergencyContact>>> contacts(int patientId) async => Ok(List.of(_contacts));

  @override
  Future<Result<EmergencyContact>> addContact(int patientId,
      {required String name, required String phone, String? relationship}) async {
    if (_contacts.length >= maxEmergencyContacts) return const Err(ConflictFailure());
    final c = EmergencyContact(id: _nextId++, name: name, phone: phone, relationship: relationship);
    _contacts.add(c);
    return Ok(c);
  }

  @override
  Future<Result<void>> deleteContact(int patientId, int contactId) async {
    _contacts.removeWhere((c) => c.id == contactId);
    return const Ok(null);
  }
}

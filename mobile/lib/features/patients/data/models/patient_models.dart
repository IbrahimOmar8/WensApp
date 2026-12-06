import '../../domain/entities/patient.dart';

Patient patientFromJson(Map<String, dynamic> j) =>
    Patient(id: (j['id'] as num).toInt(), fullName: j['fullName'] as String, linked: j['linked'] as bool? ?? false);

InviteCode inviteCodeFromJson(Map<String, dynamic> j) =>
    InviteCode(code: j['code'] as String, expiresAt: DateTime.parse(j['expiresAt'] as String));

PatientProfile profileFromJson(Map<String, dynamic> j) => PatientProfile(
      id: (j['id'] as num).toInt(),
      fullName: j['fullName'] as String,
      dateOfBirth: j['dateOfBirth'] as String?,
      gender: j['gender'] as String?,
      bloodType: j['bloodType'] as String?,
      diagnosis: j['diagnosis'] as String?,
      allergies: j['allergies'] as String?,
      doctorName: j['doctorName'] as String?,
      doctorPhone: j['doctorPhone'] as String?,
      notes: j['notes'] as String?,
    );

Map<String, dynamic> profileToJson(PatientProfile p) => {
      'fullName': p.fullName,
      'dateOfBirth': p.dateOfBirth,
      'gender': p.gender,
      'bloodType': p.bloodType,
      'diagnosis': p.diagnosis,
      'allergies': p.allergies,
      'doctorName': p.doctorName,
      'doctorPhone': p.doctorPhone,
      'notes': p.notes,
    };

EmergencyContact contactFromJson(Map<String, dynamic> j) => EmergencyContact(
      id: (j['id'] as num).toInt(),
      name: j['name'] as String,
      phone: j['phone'] as String,
      relationship: j['relationship'] as String?,
    );

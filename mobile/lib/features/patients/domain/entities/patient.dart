/// A patient profile in short form.
class Patient {
  const Patient({required this.id, required this.fullName, required this.linked});

  final int id;
  final String fullName;

  /// True when a patient device is linked to this profile.
  final bool linked;
}

class InviteCode {
  const InviteCode({required this.code, required this.expiresAt});

  final String code;
  final DateTime expiresAt;
}

/// Medical data of a patient (FR-08).
class PatientProfile {
  const PatientProfile({
    required this.id,
    required this.fullName,
    this.dateOfBirth,
    this.gender,
    this.bloodType,
    this.diagnosis,
    this.allergies,
    this.doctorName,
    this.doctorPhone,
    this.notes,
  });

  final int id;
  final String fullName;

  /// Format yyyy-MM-dd.
  final String? dateOfBirth;
  final String? gender;
  final String? bloodType;
  final String? diagnosis;
  final String? allergies;
  final String? doctorName;
  final String? doctorPhone;
  final String? notes;
}

class EmergencyContact {
  const EmergencyContact({required this.id, required this.name, required this.phone, this.relationship});

  final int id;
  final String name;
  final String phone;
  final String? relationship;
}

/// A patient can have at most this many emergency contacts (FR-09).
const maxEmergencyContacts = 5;

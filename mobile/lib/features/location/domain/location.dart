import '../../../core/error/result.dart';

class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude, this.batteryLevel, this.recordedAt});

  final double latitude;
  final double longitude;
  final int? batteryLevel;
  final DateTime? recordedAt;
}

abstract interface class LocationRepository {
  /// FR-24: the patient device sends its position.
  Future<Result<void>> send(int patientId, GeoPoint point);

  /// FR-25: the caregiver reads the last position. A patient who never sent one gives `Ok(null)`.
  Future<Result<GeoPoint?>> latest(int patientId);

  /// FR-26: an alert with high priority for every caregiver. The position is optional.
  Future<Result<void>> sos(int patientId, GeoPoint? point);
}

/// The phone's GPS.
abstract interface class DeviceLocation {
  /// Null when the permission or the GPS is off.
  Future<GeoPoint?> current();
}

/// NFR-05: the patient (or the caregiver who set up the phone) agrees to share the location.
abstract interface class LocationConsentStore {
  /// Null until the question was answered.
  Future<bool?> read();

  Future<void> write(bool agreed);
}

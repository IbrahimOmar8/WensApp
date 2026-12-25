import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:wens_mobile/core/error/result.dart';
import 'package:wens_mobile/features/location/domain/location.dart';
import 'package:wens_mobile/features/location/presentation/providers/location_providers.dart';
import 'package:wens_mobile/features/reports/domain/adherence_report.dart';
import 'package:wens_mobile/features/reports/presentation/providers/reports_providers.dart';

class FakeLocationRepository implements LocationRepository {
  FakeLocationRepository({this.last});

  GeoPoint? last;
  final List<GeoPoint> sent = [];
  final List<GeoPoint?> sosCalls = [];

  @override
  Future<Result<void>> send(int patientId, GeoPoint point) async {
    sent.add(point);
    return const Ok(null);
  }

  @override
  Future<Result<GeoPoint?>> latest(int patientId) async => Ok(last);

  @override
  Future<Result<void>> sos(int patientId, GeoPoint? point) async {
    sosCalls.add(point);
    return const Ok(null);
  }
}

class FakeDeviceLocation implements DeviceLocation {
  FakeDeviceLocation([this.point = const GeoPoint(latitude: 30.0444, longitude: 31.2357)]);

  GeoPoint? point;

  @override
  Future<GeoPoint?> current() async => point;
}

class MemoryConsentStore implements LocationConsentStore {
  MemoryConsentStore([this.value]);

  bool? value;

  @override
  Future<bool?> read() async => value;

  @override
  Future<void> write(bool agreed) async => value = agreed;
}

class FakeReportsRepository implements ReportsRepository {
  @override
  Future<Result<AdherenceReport>> adherence(int patientId, {required DateTime from, required DateTime to}) async =>
      Ok(sampleReport);
}

final sampleReport = AdherenceReport(
  patientName: 'Hassan Ali',
  from: DateTime(2030, 1, 1),
  to: DateTime(2030, 1, 7),
  totals: const DoseCounts(taken: 6, skipped: 1, missed: 1),
  percent: 75,
  medications: const [
    MedicationAdherence(name: 'Donepezil', dosage: '5 mg', counts: DoseCounts(taken: 6, skipped: 1, missed: 1), percent: 75),
  ],
  days: [DayAdherence(date: DateTime(2030, 1, 1), counts: const DoseCounts(taken: 1, skipped: 0, missed: 1), percent: 50)],
);

/// Overrides that keep the location code away from the phone's GPS and storage.
List<Override> locationOverrides({
  FakeLocationRepository? repo,
  FakeDeviceLocation? device,
  MemoryConsentStore? consent,
  bool agreed = true,
}) =>
    [
      locationRepositoryProvider.overrideWithValue(repo ?? FakeLocationRepository()),
      deviceLocationProvider.overrideWithValue(device ?? FakeDeviceLocation()),
      locationConsentStoreProvider.overrideWithValue(consent ?? MemoryConsentStore(agreed)),
      reportsRepositoryProvider.overrideWithValue(FakeReportsRepository()),
    ];

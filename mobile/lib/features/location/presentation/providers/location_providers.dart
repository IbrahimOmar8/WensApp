import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../data/geolocator_device_location.dart';
import '../../data/location_repository_impl.dart';
import '../../data/shared_prefs_consent_store.dart';
import '../../domain/location.dart';

final locationRepositoryProvider = Provider<LocationRepository>((ref) => LocationRepositoryImpl(ref.watch(dioProvider)));
final deviceLocationProvider = Provider<DeviceLocation>((ref) => GeolocatorDeviceLocation());
final locationConsentStoreProvider = Provider<LocationConsentStore>((ref) => SharedPrefsConsentStore());

/// The last known position of a patient, for the caregiver.
final latestLocationProvider = FutureProvider.family<GeoPoint?, int>((ref, patientId) async {
  final result = await ref.watch(locationRepositoryProvider).latest(patientId);
  return result.when(ok: (v) => v, err: (f) => throw f);
});

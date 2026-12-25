import 'package:geolocator/geolocator.dart';

import '../domain/location.dart';

class GeolocatorDeviceLocation implements DeviceLocation {
  @override
  Future<GeoPoint?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return null;
      final p = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
      );
      return GeoPoint(latitude: p.latitude, longitude: p.longitude, recordedAt: DateTime.now());
    } on Object {
      return null;
    }
  }
}

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/location.dart';

class SharedPrefsConsentStore implements LocationConsentStore {
  static const _key = 'location_consent';

  @override
  Future<bool?> read() async => (await SharedPreferences.getInstance()).getBool(_key);

  @override
  Future<void> write(bool agreed) async => (await SharedPreferences.getInstance()).setBool(_key, agreed);
}

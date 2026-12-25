import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/pending_dose_action.dart';

class SharedPrefsPendingActionsStore implements PendingActionsStore {
  static const _key = 'pending_dose_actions';

  @override
  Future<List<PendingDoseAction>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    return [for (final e in jsonDecode(raw) as List<dynamic>) PendingDoseAction.fromJson(e as Map<String, dynamic>)];
  }

  @override
  Future<void> save(List<PendingDoseAction> actions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode([for (final a in actions) a.toJson()]));
  }
}

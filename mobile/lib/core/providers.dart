import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/app_config.dart';
import 'network/api_client.dart';
import 'session/session_events.dart';
import 'storage/session_storage.dart';

final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());

final sessionStorageProvider = Provider<SessionStorage>((ref) => SecureSessionStorage());

final sessionEventsProvider = Provider<SessionEvents>((ref) {
  final events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
});

final dioProvider = Provider<Dio>((ref) {
  return createApiClient(
    config: ref.watch(appConfigProvider),
    storage: ref.watch(sessionStorageProvider),
    onUnauthorized: ref.read(sessionEventsProvider).expire,
  );
});

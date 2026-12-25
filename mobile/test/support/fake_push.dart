import 'dart:async';

import 'package:wens_mobile/core/error/result.dart';
import 'package:wens_mobile/features/push/domain/push.dart';

class FakePushMessaging implements PushMessaging {
  FakePushMessaging({this.configured = true, this.tokenValue = 'token-1', this.launch});

  final bool configured;
  final String? tokenValue;
  PushMessage? launch;
  final refresh = StreamController<String>.broadcast();
  final foreground = StreamController<PushMessage>.broadcast();
  final taps = StreamController<PushMessage>.broadcast();
  int starts = 0;

  @override
  Future<bool> start() async {
    starts++;
    return configured;
  }

  @override
  Future<String?> token() async => tokenValue;
  @override
  Stream<String> get onTokenRefresh => refresh.stream;
  @override
  Stream<PushMessage> get onForeground => foreground.stream;
  @override
  Stream<PushMessage> get onTap => taps.stream;
  @override
  Future<PushMessage?> launchMessage() async => launch;
}

class FakeDevicesRepository implements DevicesRepository {
  final registered = <String>[];
  final unregistered = <String>[];

  @override
  Future<Result<void>> register(String fcmToken) async {
    registered.add(fcmToken);
    return const Ok(null);
  }

  @override
  Future<Result<void>> unregister(String fcmToken) async {
    unregistered.add(fcmToken);
    return const Ok(null);
  }
}

import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../domain/push.dart';

PushMessage _convert(RemoteMessage m) =>
    PushMessage.fromData(m.data, title: m.notification?.title, body: m.notification?.body);

class FirebasePushMessaging implements PushMessaging {
  bool _started = false;

  FirebaseMessaging get _fm => FirebaseMessaging.instance;

  @override
  Future<bool> start() async {
    if (_started) return true;
    try {
      // Throws when google-services.json is not part of the build.
      await Firebase.initializeApp();
      _started = true;
      return true;
    } on Object catch (e) {
      debugPrint('Push is off: Firebase is not configured ($e)');
      return false;
    }
  }

  @override
  Future<String?> token() async {
    if (!_started) return null;
    try {
      await _fm.requestPermission(alert: true, badge: true, sound: true);
      // getToken is marked deprecated in favour of registration by installation id, which is off by
      // default and which the server (FCM registration tokens) does not use yet.
      // ignore: deprecated_member_use
      return await _fm.getToken();
    } on Object catch (e) {
      debugPrint('Could not get the push token: $e');
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get onTokenRefresh => _started ? _fm.onTokenRefresh : const Stream.empty();

  @override
  Stream<PushMessage> get onForeground => _started ? FirebaseMessaging.onMessage.map(_convert) : const Stream.empty();

  @override
  Stream<PushMessage> get onTap => _started ? FirebaseMessaging.onMessageOpenedApp.map(_convert) : const Stream.empty();

  @override
  Future<PushMessage?> launchMessage() async {
    if (!_started) return null;
    final m = await _fm.getInitialMessage();
    return m == null ? null : _convert(m);
  }
}

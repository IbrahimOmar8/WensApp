import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../medications/domain/entities/medication.dart';
import '../domain/reminder_scheduler.dart';

/// Alarms with flutter_local_notifications. The notification id is the dose id.
/// Exact alarms are used so a reminder is not delayed by battery saving (NFR-01).
class LocalNotificationsScheduler implements ReminderScheduler {
  LocalNotificationsScheduler();

  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<int>.broadcast();
  Future<void>? _ready;

  static const _channel = AndroidNotificationDetails(
    'dose_reminders',
    'Medicine reminders',
    channelDescription: 'Reminders to take a medicine',
    importance: Importance.max,
    priority: Priority.high,
    category: AndroidNotificationCategory.alarm,
    fullScreenIntent: true,
    playSound: true,
    enableVibration: true,
  );

  Future<void> _init() => _ready ??= () async {
        tzdata.initializeTimeZones();
        try {
          tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
        } on Object {
          // Keep UTC; reminders would be off by the offset, so log it.
          debugPrint('Could not read the device time zone');
        }
        await _plugin.initialize(
          settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
          onDidReceiveNotificationResponse: (r) {
            final id = int.tryParse(r.payload ?? '');
            if (id != null) _taps.add(id);
          },
        );
        final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        await android?.requestNotificationsPermission();
      }();

  Future<void> _schedule(Dose dose, tz.TZDateTime at) => _plugin.zonedSchedule(
        id: dose.id,
        title: dose.medicationName,
        body: dose.dosage,
        scheduledDate: at,
        notificationDetails: const NotificationDetails(android: _channel),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: '${dose.id}',
      );

  @override
  Future<void> sync(List<Dose> doses) async {
    await _init();
    final now = tz.TZDateTime.now(tz.local);
    for (final d in doses) {
      final at = tz.TZDateTime.from(d.scheduledAt, tz.local);
      if (d.status == DoseStatus.pending && at.isAfter(now)) {
        await _schedule(d, at);
      } else {
        await _plugin.cancel(id: d.id);
      }
    }
  }

  @override
  Future<void> snooze(Dose dose, Duration delay) async {
    await _init();
    await _schedule(dose, tz.TZDateTime.now(tz.local).add(delay));
  }

  @override
  Future<void> cancel(int doseId) async {
    await _init();
    await _plugin.cancel(id: doseId);
  }

  @override
  Stream<int> get taps {
    _init();
    return _taps.stream;
  }

  @override
  Future<int?> launchDoseId() async {
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details == null || !details.didNotificationLaunchApp) return null;
    return int.tryParse(details.notificationResponse?.payload ?? '');
  }
}

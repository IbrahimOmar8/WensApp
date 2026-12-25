import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:wens_mobile/features/medications/domain/entities/medication.dart';
import 'package:wens_mobile/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:wens_mobile/features/reminders/domain/pending_dose_action.dart';
import 'package:wens_mobile/features/reminders/domain/reminder_scheduler.dart';

class MemoryPendingStore implements PendingActionsStore {
  List<PendingDoseAction> items = [];

  @override
  Future<List<PendingDoseAction>> load() async => List.of(items);

  @override
  Future<void> save(List<PendingDoseAction> actions) async => items = List.of(actions);
}

/// Remembers what the app asked the phone to schedule.
class RecordingScheduler extends NoopReminderScheduler {
  final List<String> calls = [];

  @override
  Future<void> sync(List<Dose> doses) async => calls.add('sync:${doses.length}');

  @override
  Future<void> snooze(Dose dose, Duration delay) async => calls.add('snooze:${dose.id}:${delay.inMinutes}');

  @override
  Future<void> cancel(int doseId) async => calls.add('cancel:$doseId');
}

/// Keeps alarms and the offline queue away from the phone.
List<Override> reminderOverrides({RecordingScheduler? scheduler, MemoryPendingStore? store}) => [
      reminderSchedulerProvider.overrideWithValue(scheduler ?? RecordingScheduler()),
      pendingActionsStoreProvider.overrideWithValue(store ?? MemoryPendingStore()),
    ];

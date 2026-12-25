import '../../medications/domain/entities/medication.dart';

/// Local alarms for doses. They work without internet (FR-14, NFR-02).
abstract interface class ReminderScheduler {
  /// Makes the alarms match [doses]: one for every pending dose in the future, none for the rest.
  Future<void> sync(List<Dose> doses);

  /// A new alarm for [dose] after [delay] (FR-16).
  Future<void> snooze(Dose dose, Duration delay);

  Future<void> cancel(int doseId);

  /// Dose ids the user opened from a notification.
  Stream<int> get taps;

  /// The dose that opened the app from a notification, once.
  Future<int?> launchDoseId();
}

/// Used in tests and when notifications are not available.
class NoopReminderScheduler implements ReminderScheduler {
  const NoopReminderScheduler();

  @override
  Future<void> sync(List<Dose> doses) async {}

  @override
  Future<void> snooze(Dose dose, Duration delay) async {}

  @override
  Future<void> cancel(int doseId) async {}

  @override
  Stream<int> get taps => const Stream.empty();

  @override
  Future<int?> launchDoseId() async => null;
}

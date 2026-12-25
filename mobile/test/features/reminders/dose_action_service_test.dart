import 'package:flutter_test/flutter_test.dart';
import 'package:wens_mobile/core/error/failure.dart';
import 'package:wens_mobile/core/error/result.dart';
import 'package:wens_mobile/features/medications/domain/entities/medication.dart';
import 'package:wens_mobile/features/reminders/domain/dose_action_service.dart';

import '../../support/fake_medications.dart';
import '../../support/fake_reminders.dart';

Dose _dose(int id) => Dose(
      id: id,
      medicationName: 'Donepezil',
      dosage: '5 mg',
      scheduledAt: DateTime(2030, 1, 1, 8),
      status: DoseStatus.pending,
    );

void main() {
  late FakeMedicationsRepository repo;
  late MemoryPendingStore store;
  late RecordingScheduler scheduler;
  late DoseActionService service;

  setUp(() {
    repo = FakeMedicationsRepository(doses: [_dose(1), _dose(2)]);
    store = MemoryPendingStore();
    scheduler = RecordingScheduler();
    service = DoseActionService(repo, store, scheduler, clock: () => DateTime(2030, 1, 1, 8, 5));
  });

  test('taken is sent and its alarm is cancelled', () async {
    final r = await service.perform(_dose(1), DoseAction.taken);
    expect((r as Ok<DoseActionOutcome>).value, DoseActionOutcome.sent);
    expect(repo.actions, [(1, DoseAction.taken)]);
    expect(scheduler.calls, ['cancel:1']);
    expect(store.items, isEmpty);
  });

  test('snooze schedules a new alarm in 10 minutes', () async {
    await service.perform(_dose(1), DoseAction.snooze);
    expect(scheduler.calls, ['snooze:1:10']);
  });

  test('offline: the action is queued with its time and the alarm still changes', () async {
    repo.actFailure = const NetworkFailure();
    final r = await service.perform(_dose(1), DoseAction.taken);
    expect((r as Ok<DoseActionOutcome>).value, DoseActionOutcome.queued);
    expect(store.items.single.doseId, 1);
    expect(store.items.single.at, DateTime(2030, 1, 1, 8, 5));
    expect(scheduler.calls, ['cancel:1']);
  });

  test('a refused action is an error and nothing is queued', () async {
    repo.actFailure = const ConflictFailure();
    final r = await service.perform(_dose(1), DoseAction.snooze);
    expect(r, isA<Err<DoseActionOutcome>>());
    expect(store.items, isEmpty);
    expect(scheduler.calls, isEmpty);
  });

  test('flush sends the queue in order and empties it', () async {
    repo.actFailure = const NetworkFailure();
    await service.perform(_dose(1), DoseAction.taken);
    await service.perform(_dose(2), DoseAction.skipped);
    repo.actFailure = null;
    expect(await service.flush(), 2);
    expect(repo.actions, [(1, DoseAction.taken), (2, DoseAction.skipped)]);
    expect(store.items, isEmpty);
  });

  test('flush keeps the queue while the network is down', () async {
    repo.actFailure = const NetworkFailure();
    await service.perform(_dose(1), DoseAction.taken);
    expect(await service.flush(), 0);
    expect(store.items, hasLength(1));
  });

  test('flush drops an action the server refuses', () async {
    repo.actFailure = const NetworkFailure();
    await service.perform(_dose(1), DoseAction.taken);
    repo.actFailure = const ConflictFailure();
    expect(await service.flush(), 0);
    expect(store.items, isEmpty);
  });
}

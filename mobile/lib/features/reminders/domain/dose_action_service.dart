import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../medications/domain/entities/medication.dart';
import '../../medications/domain/repositories/medications_repository.dart';
import 'pending_dose_action.dart';
import 'reminder_scheduler.dart';

enum DoseActionOutcome {
  /// The server has the action.
  sent,

  /// The phone is offline. The action is saved and sent later with its real time.
  queued,
}

/// Applies a patient's answer to a dose: server call, offline queue and local alarms (UC-12).
class DoseActionService {
  DoseActionService(this._repository, this._store, this._scheduler, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  /// FR-16: how long a snooze lasts.
  static const snoozeDelay = Duration(minutes: 10);

  final MedicationsRepository _repository;
  final PendingActionsStore _store;
  final ReminderScheduler _scheduler;
  final DateTime Function() _clock;

  Future<Result<DoseActionOutcome>> perform(Dose dose, DoseAction action) async {
    final now = _clock();
    final result = await _repository.act(dose.id, action, actionAt: now);
    final outcome = await result.when<Future<Result<DoseActionOutcome>>>(
      ok: (_) async => const Ok(DoseActionOutcome.sent),
      err: (f) async {
        if (f is NetworkFailure) {
          await _store.save([...await _store.load(), PendingDoseAction(doseId: dose.id, action: action, at: now)]);
          return const Ok(DoseActionOutcome.queued);
        }
        return Err(f);
      },
    );
    if (outcome is Ok<DoseActionOutcome>) {
      if (action == DoseAction.snooze) {
        await _scheduler.snooze(dose, snoozeDelay);
      } else {
        await _scheduler.cancel(dose.id);
      }
    }
    return outcome;
  }

  /// Sends the saved actions in order. Stops at the first network error.
  /// An action the server refuses (for example the dose is already final) is dropped.
  /// @return how many were sent
  Future<int> flush() async {
    final queue = [...await _store.load()];
    var sent = 0;
    while (queue.isNotEmpty) {
      final next = queue.first;
      final result = await _repository.act(next.doseId, next.action, actionAt: next.at);
      if (result is Err<Dose> && result.failure is NetworkFailure) break;
      queue.removeAt(0);
      if (result is Ok<Dose>) sent++;
    }
    await _store.save(queue);
    return sent;
  }
}

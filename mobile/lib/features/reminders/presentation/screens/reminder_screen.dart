import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../app/theme.dart';
import '../../../../core/error/failure.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../medications/domain/entities/medication.dart';
import '../../../medications/presentation/providers/medications_providers.dart';
import '../../../patients/presentation/providers/patients_providers.dart';
import '../../domain/dose_action_service.dart';
import '../providers/reminders_providers.dart';

/// UC-12: the screen the patient sees when a reminder rings. One decision, three big buttons.
class ReminderScreen extends ConsumerStatefulWidget {
  const ReminderScreen({super.key, required this.doseId});

  final int doseId;

  @override
  ConsumerState<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends ConsumerState<ReminderScreen> {
  bool _busy = false;

  Future<void> _answer(Dose dose, DoseAction action) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    final result = await ref.read(doseActionServiceProvider).perform(dose, action);
    if (!mounted) return;
    setState(() => _busy = false);
    result.when(
      ok: (outcome) {
        final patientId = ref.read(myPatientProvider).value?.id;
        if (patientId != null) ref.invalidate(todayDosesProvider(patientId));
        messenger.showSnackBar(SnackBar(
          content: Text(outcome == DoseActionOutcome.queued ? l10n.actionSaved : l10n.actionSent),
        ));
        router.go(Routes.patientHome);
      },
      err: (f) => messenger.showSnackBar(SnackBar(
        content: Text(f is ConflictFailure
            ? (action == DoseAction.snooze ? l10n.snoozeLimit : l10n.alreadyAnswered)
            : f.message(l10n)),
      )),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final patient = ref.watch(myPatientProvider).value;
    final doses = patient == null ? null : ref.watch(todayDosesProvider(patient.id));
    final dose = doses?.value?.where((d) => d.id == widget.doseId).firstOrNull;

    return Theme(
      data: AppTheme.patient(),
      child: Builder(builder: (context) {
        final text = Theme.of(context).textTheme;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.reminderTitle),
            leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.go(Routes.patientHome)),
          ),
          body: dose == null
              ? Center(child: doses?.isLoading ?? true ? const CircularProgressIndicator() : Text(l10n.alreadyAnswered, style: text.titleLarge))
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Spacer(),
                      Icon(Icons.medication, size: 96, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(height: 16),
                      Text(dose.medicationName, textAlign: TextAlign.center, style: text.headlineLarge),
                      Text(dose.dosage, textAlign: TextAlign.center, style: text.headlineSmall),
                      const SizedBox(height: 8),
                      Text(
                        MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(dose.scheduledAt)),
                        textAlign: TextAlign.center,
                        style: text.titleLarge,
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: _busy ? null : () => _answer(dose, DoseAction.taken),
                        icon: const Icon(Icons.check),
                        label: Text(l10n.doseTaken),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(64), textStyle: const TextStyle(fontSize: 20)),
                        onPressed: _busy ? null : () => _answer(dose, DoseAction.snooze),
                        icon: const Icon(Icons.snooze),
                        label: Text(l10n.doseSnooze),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        style: TextButton.styleFrom(minimumSize: const Size.fromHeight(56), textStyle: const TextStyle(fontSize: 18)),
                        onPressed: _busy ? null : () => _answer(dose, DoseAction.skipped),
                        child: Text(l10n.doseSkip),
                      ),
                    ],
                  ),
                ),
        );
      }),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../reminders/presentation/providers/reminders_providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../patients/presentation/providers/patients_providers.dart';
import '../../domain/entities/medication.dart';
import '../providers/medications_providers.dart';

/// Today's doses in a simple list. The next pending dose is highlighted (US-12).
/// Text and rows are large because it is shown inside the patient theme.
///
/// On the patient device ([forPatient] true) it also keeps the local alarms in step with the list,
/// sends actions that were saved while offline, and opens the reminder screen from a notification.
/// A caregiver sees the same list and can record a pending or missed dose as taken (US-17).
class TodayDoseList extends ConsumerStatefulWidget {
  const TodayDoseList({super.key, required this.patientId, this.forPatient = true});

  final int patientId;
  final bool forPatient;

  @override
  ConsumerState<TodayDoseList> createState() => _TodayDoseListState();
}

class _TodayDoseListState extends ConsumerState<TodayDoseList> {
  StreamSubscription<int>? _taps;

  int get patientId => widget.patientId;

  @override
  void initState() {
    super.initState();
    if (!widget.forPatient) return;
    final scheduler = ref.read(reminderSchedulerProvider);
    _taps = scheduler.taps.listen((id) {
      if (mounted) context.go('${Routes.patientHome}/reminder/$id');
    });
    Future(() async {
      final sent = await ref.read(doseActionServiceProvider).flush();
      if (sent > 0 && mounted) ref.invalidate(todayDosesProvider(patientId));
      final launch = await scheduler.launchDoseId();
      if (launch != null && mounted) context.go('${Routes.patientHome}/reminder/$launch');
    });
  }

  @override
  void dispose() {
    _taps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.forPatient) {
      ref.listen(todayDosesProvider(patientId), (_, next) {
        final list = next.value;
        if (list != null) ref.read(reminderSchedulerProvider).sync(list);
      });
    }
    final l10n = AppLocalizations.of(context);
    final doses = ref.watch(todayDosesProvider(patientId));
    final textTheme = Theme.of(context).textTheme;
    return doses.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(asFailure(e).message(l10n), style: textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: () => ref.invalidate(todayDosesProvider(patientId)), child: Text(l10n.tryAgain)),
          ],
        ),
      ),
      data: (list) {
        if (list.isEmpty) {
          return Center(child: Text(l10n.noDosesToday, style: textTheme.titleLarge, textAlign: TextAlign.center));
        }
        final next = list.where((d) => d.status == DoseStatus.pending).firstOrNull;
        return RefreshIndicator(
          onRefresh: () async => ref.refresh(todayDosesProvider(patientId).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              for (final d in list)
                _DoseTile(dose: d, isNext: d.id == next?.id, forPatient: widget.forPatient, patientId: patientId),
            ],
          ),
        );
      },
    );
  }
}

class _DoseTile extends ConsumerWidget {
  const _DoseTile({required this.dose, required this.isNext, required this.forPatient, required this.patientId});

  final Dose dose;
  final bool isNext;
  final bool forPatient;
  final int patientId;

  Future<void> _markTaken(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(medicationsRepositoryProvider).act(dose.id, DoseAction.taken);
    result.when(
      ok: (_) => ref.invalidate(todayDosesProvider(patientId)),
      err: (f) => messenger.showSnackBar(SnackBar(content: Text(f.message(l10n)))),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final time = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(dose.scheduledAt));
    final (icon, color, label) = switch (dose.status) {
      DoseStatus.pending => (Icons.schedule, scheme.primary, l10n.doseStatusPending),
      DoseStatus.taken => (Icons.check_circle, Colors.green.shade700, l10n.doseStatusTaken),
      DoseStatus.skipped => (Icons.skip_next, scheme.outline, l10n.doseStatusSkipped),
      DoseStatus.missed => (Icons.error, scheme.error, l10n.doseStatusMissed),
    };
    return Card(
      color: isNext ? scheme.primaryContainer : null,
      shape: isNext ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: scheme.primary, width: 2)) : null,
      child: ListTile(
        minVerticalPadding: 16,
        leading: Icon(icon, color: color, size: 36, semanticLabel: label),
        title: Text('$time  ${dose.medicationName}', style: Theme.of(context).textTheme.titleLarge),
        subtitle: Text(isNext ? '${dose.dosage} · ${l10n.nextDose}' : dose.dosage),
        onTap: forPatient && dose.status == DoseStatus.pending
            ? () => context.go('${Routes.patientHome}/reminder/${dose.id}')
            : null,
        trailing: !forPatient && (dose.status == DoseStatus.pending || dose.status == DoseStatus.missed)
            ? OutlinedButton(onPressed: () => _markTaken(context, ref), child: Text(l10n.markTaken))
            : Text(label),
      ),
    );
  }
}

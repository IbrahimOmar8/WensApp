import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../patients/presentation/providers/patients_providers.dart';
import '../../domain/entities/medication.dart';
import '../providers/medications_providers.dart';

/// Today's doses in a simple list. The next pending dose is highlighted (US-12).
/// Text and rows are large because it is shown inside the patient theme.
class TodayDoseList extends ConsumerWidget {
  const TodayDoseList({super.key, required this.patientId});

  final int patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            children: [for (final d in list) _DoseTile(dose: d, isNext: d.id == next?.id)],
          ),
        );
      },
    );
  }
}

class _DoseTile extends StatelessWidget {
  const _DoseTile({required this.dose, required this.isNext});

  final Dose dose;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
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
        trailing: Text(label),
      ),
    );
  }
}

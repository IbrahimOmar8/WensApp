import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../patients/presentation/providers/patients_providers.dart' show asFailure;
import '../../domain/entities/alert.dart';
import '../providers/alerts_providers.dart';

/// FR-21: the alert inbox of a patient, newest first.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key, required this.patientId});

  final int patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final alerts = ref.watch(alertsProvider(patientId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.alerts)),
      body: alerts.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(asFailure(e).message(l10n)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => ref.invalidate(alertsProvider(patientId)), child: Text(l10n.tryAgain)),
          ]),
        ),
        data: (list) => list.isEmpty
            ? Center(child: Text(l10n.noAlerts))
            : RefreshIndicator(
                onRefresh: () async => ref.refresh(alertsProvider(patientId).future),
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (_, i) => _AlertTile(alert: list[i], patientId: patientId),
                ),
              ),
      ),
    );
  }
}

class _AlertTile extends ConsumerWidget {
  const _AlertTile({required this.alert, required this.patientId});

  final Alert alert;
  final int patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final when = MaterialLocalizations.of(context);
    return ListTile(
      leading: Icon(
        alert.type == AlertType.sos ? Icons.sos : Icons.error,
        color: alert.acknowledged ? scheme.outline : scheme.error,
      ),
      title: Text(alert.message),
      subtitle: Text('${when.formatShortDate(alert.createdAt)}  ${when.formatTimeOfDay(TimeOfDay.fromDateTime(alert.createdAt))}'),
      trailing: alert.acknowledged
          ? Text(l10n.acknowledged)
          : FilledButton.tonal(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final result = await ref.read(alertsRepositoryProvider).acknowledge(alert.id);
                result.when(
                  ok: (_) => ref.invalidate(alertsProvider(patientId)),
                  err: (f) => messenger.showSnackBar(SnackBar(content: Text(f.message(l10n)))),
                );
              },
              child: Text(l10n.acknowledge),
            ),
    );
  }
}

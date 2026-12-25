import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../patients/presentation/providers/patients_providers.dart' show asFailure;
import '../providers/location_providers.dart';

/// FR-25: where the patient was last seen.
class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key, required this.patientId});

  final int patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loc = ref.watch(latestLocationProvider(patientId));
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.location),
        actions: [IconButton(tooltip: l10n.tryAgain, icon: const Icon(Icons.refresh), onPressed: () => ref.invalidate(latestLocationProvider(patientId)))],
      ),
      body: loc.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(asFailure(e).message(l10n))),
        data: (p) => p == null
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noLocationYet, textAlign: TextAlign.center)))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Icon(Icons.location_on, size: 72),
                  const SizedBox(height: 8),
                  Text('${p.latitude.toStringAsFixed(5)}, ${p.longitude.toStringAsFixed(5)}',
                      textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall),
                  if (p.recordedAt != null)
                    Text(
                      '${l10n.lastSeen}: ${dates.formatShortDate(p.recordedAt!)} ${dates.formatTimeOfDay(TimeOfDay.fromDateTime(p.recordedAt!))}',
                      textAlign: TextAlign.center,
                    ),
                  if (p.batteryLevel != null) Text('${l10n.battery}: ${p.batteryLevel}%', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    icon: const Icon(Icons.map),
                    label: Text(l10n.openInMaps),
                    onPressed: () => launchUrl(
                      Uri.parse('https://www.google.com/maps?q=${p.latitude},${p.longitude}'),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

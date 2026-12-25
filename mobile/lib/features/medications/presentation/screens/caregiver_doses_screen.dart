import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../widgets/today_dose_list.dart';

/// The caregiver's view of today's doses. A pending or missed dose can be recorded as taken (US-17).
class CaregiverDosesScreen extends ConsumerWidget {
  const CaregiverDosesScreen({super.key, required this.patientId});

  final int patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.dosesToday)),
      body: Padding(
        padding: const EdgeInsets.all(8),
        child: TodayDoseList(patientId: patientId, forPatient: false),
      ),
    );
  }
}

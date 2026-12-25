import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../patients/presentation/providers/patients_providers.dart';
import '../../../location/presentation/widgets/patient_safety_panel.dart';
import '../../../medications/presentation/widgets/today_dose_list.dart';
import '../widgets/link_device_view.dart';

/// Home of the patient device. It uses the patient theme: larger text and buttons.
/// Until the device is linked with an invitation code, it asks for the code (UC-10).
/// Sprint 2 adds the Today list, Sprint 3 the reminder screen and SOS.
class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).value;
    final mine = ref.watch(myPatientProvider);
    return Theme(
      data: AppTheme.patient(),
      child: Builder(
        builder: (context) {
          final textTheme = Theme.of(context).textTheme;
          return Scaffold(
            appBar: AppBar(
              title: Text(l10n.patientHomeTitle),
              actions: [
                IconButton(
                  tooltip: l10n.logout,
                  icon: const Icon(Icons.logout),
                  onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                ),
              ],
            ),
            body: mine.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(asFailure(e).message(l10n), textAlign: TextAlign.center, style: textTheme.titleLarge),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: () => ref.invalidate(myPatientProvider), child: Text(l10n.tryAgain)),
                    ],
                  ),
                ),
              ),
              data: (patient) => patient == null
                  ? const LinkDeviceView()
                  : Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.welcomeUser(patient.fullName.isNotEmpty ? patient.fullName : (user?.fullName ?? '')),
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.todayTitle, textAlign: TextAlign.center, style: textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Expanded(child: TodayDoseList(patientId: patient.id)),
                          const SizedBox(height: 8),
                          PatientSafetyPanel(patientId: patient.id),
                        ],
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}

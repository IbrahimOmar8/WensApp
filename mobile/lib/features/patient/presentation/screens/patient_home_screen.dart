import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Placeholder. Sprint 2 adds the Today list, Sprint 3 the reminder screen and SOS.
/// It uses the patient theme: larger text and buttons.
class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).value;
    return Theme(
      data: AppTheme.patient(),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(l10n.patientHomeTitle)),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (user != null) Text(l10n.welcomeUser(user.fullName), textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 16),
                Text(l10n.patientHomeEmpty, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () => ref.read(authControllerProvider.notifier).logout(),
                  child: Text(l10n.logout),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

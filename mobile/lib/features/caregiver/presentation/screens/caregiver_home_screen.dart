import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../patients/presentation/providers/patients_providers.dart';

/// The caregiver's patient list. Sprint 2 adds the medicines of each patient.
class CaregiverHomeScreen extends ConsumerWidget {
  const CaregiverHomeScreen({super.key});

  Future<void> _addPatient(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(context: context, builder: (_) => const _AddPatientDialog());
    if (name == null) return;
    final result = await ref.read(patientsProvider.notifier).create(name);
    result.when(
      ok: (_) {},
      err: (f) => messenger.showSnackBar(SnackBar(content: Text(f.message(l10n)))),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).value;
    final patients = ref.watch(patientsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.caregiverHomeTitle),
        actions: [
          IconButton(
            tooltip: l10n.logout,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPatient(context, ref),
        icon: const Icon(Icons.person_add),
        label: Text(l10n.addPatient),
      ),
      body: patients.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorView(
          message: asFailure(e).message(l10n),
          onRetry: () => ref.invalidate(patientsProvider),
        ),
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            if (user != null) Text(l10n.welcomeUser(user.fullName), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            if (list.isEmpty) Text(l10n.caregiverHomeEmpty),
            for (final p in list)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(p.fullName),
                  subtitle: Text(p.linked ? l10n.deviceLinked : l10n.deviceNotLinked),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('${Routes.caregiverHome}/patients/${p.id}'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddPatientDialog extends StatefulWidget {
  const _AddPatientDialog();

  @override
  State<_AddPatientDialog> createState() => _AddPatientDialogState();
}

class _AddPatientDialogState extends State<_AddPatientDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.addPatient),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: l10n.patientName),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () {
            final name = _controller.text.trim();
            if (name.isNotEmpty) Navigator.pop(context, name);
          },
          child: Text(l10n.add),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).tryAgain)),
          ],
        ),
      ),
    );
  }
}

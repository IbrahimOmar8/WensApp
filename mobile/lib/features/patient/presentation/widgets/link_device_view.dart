import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../patients/presentation/providers/patients_providers.dart';

/// Asks for the 6-digit invitation code of the caregiver.
class LinkDeviceView extends ConsumerStatefulWidget {
  const LinkDeviceView({super.key});

  @override
  ConsumerState<LinkDeviceView> createState() => _LinkDeviceViewState();
}

class _LinkDeviceViewState extends ConsumerState<LinkDeviceView> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loading = true);
    final result = await ref.read(myPatientProvider.notifier).link(_code.text.trim());
    if (!mounted) return;
    setState(() => _loading = false);
    result.when(
      ok: (_) {},
      err: (f) => messenger.showSnackBar(
        SnackBar(
          content: Text(switch (f) {
            ValidationFailure() => l10n.errorBadCode,
            ConflictFailure() => l10n.errorAlreadyLinked,
            _ => f.message(l10n),
          }),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.linkTitle, textAlign: TextAlign.center, style: textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text(l10n.linkInstructions, textAlign: TextAlign.center, style: textTheme.titleMedium),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(letterSpacing: 6),
                  decoration: InputDecoration(labelText: l10n.codeLabel, counterText: ''),
                  validator: (v) => RegExp(r'^\d{6}$').hasMatch(v?.trim() ?? '') ? null : l10n.errorCodeFormat,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(height: 26, width: 26, child: CircularProgressIndicator(strokeWidth: 3))
                      : Text(l10n.linkButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

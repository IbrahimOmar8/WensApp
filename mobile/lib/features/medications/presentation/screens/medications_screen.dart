import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/result.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../patients/presentation/providers/patients_providers.dart';
import '../../domain/entities/medication.dart';
import '../providers/medications_providers.dart';
import '../widgets/schedule_dialog.dart';

/// The medicines of one patient, managed by the caregiver (UC-04).
class MedicationsScreen extends ConsumerWidget {
  const MedicationsScreen({super.key, required this.patientId});

  final int patientId;

  /// Runs [action], shows an error if it failed, and refreshes the list.
  Future<void> _run<T>(BuildContext context, WidgetRef ref, Future<Result<T>> Function() action) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await action();
    result.when(
      ok: (_) {
        ref.invalidate(medicationsProvider(patientId));
        ref.invalidate(todayDosesProvider(patientId));
      },
      err: (f) => messenger.showSnackBar(SnackBar(content: Text(f.message(l10n)))),
    );
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final input = await showDialog<_MedInput>(context: context, builder: (_) => const _MedicationDialog());
    if (input == null || !context.mounted) return;
    await _run(
      context,
      ref,
      () => ref.read(medicationsRepositoryProvider).create(
            patientId,
            name: input.name,
            dosage: input.dosage,
            instructions: input.instructions,
            schedules: input.schedules,
          ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Medication m) async {
    final input = await showDialog<_MedInput>(context: context, builder: (_) => _MedicationDialog(initial: m));
    if (input == null || !context.mounted) return;
    await _run(
      context,
      ref,
      () => ref.read(medicationsRepositoryProvider).update(
            m.id,
            name: input.name,
            dosage: input.dosage,
            instructions: input.instructions,
          ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Medication m) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deleteMedicineQuestion(m.name)),
        content: Text(l10n.deleteMedicineHint),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await _run(context, ref, () => ref.read(medicationsRepositoryProvider).delete(m.id));
  }

  Future<void> _addTime(BuildContext context, WidgetRef ref, Medication m) async {
    final schedule = await showScheduleDialog(context);
    if (schedule == null || !context.mounted) return;
    await _run(context, ref, () => ref.read(medicationsRepositoryProvider).addSchedule(m.id, schedule));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final meds = ref.watch(medicationsProvider(patientId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.medicines)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.addMedicine),
      ),
      body: meds.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(asFailure(e).message(l10n)),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: () => ref.invalidate(medicationsProvider(patientId)), child: Text(l10n.tryAgain)),
            ],
          ),
        ),
        data: (list) => list.isEmpty
            ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noMedicinesYet, textAlign: TextAlign.center)))
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                children: [
                  for (final m in list)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text('${m.name} · ${m.dosage}', style: Theme.of(context).textTheme.titleMedium),
                                ),
                                IconButton(
                                  tooltip: l10n.editMedicine,
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () => _edit(context, ref, m),
                                ),
                                IconButton(
                                  tooltip: l10n.delete,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _delete(context, ref, m),
                                ),
                              ],
                            ),
                            if (m.instructions != null) Text(m.instructions!),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                for (final s in m.schedules)
                                  InputChip(
                                    label: Text(describeSchedule(context, s)),
                                    onDeleted: () => _run(
                                      context,
                                      ref,
                                      () => ref.read(medicationsRepositoryProvider).deleteSchedule(s.id!),
                                    ),
                                  ),
                                ActionChip(
                                  avatar: const Icon(Icons.add_alarm, size: 18),
                                  label: Text(l10n.addTime),
                                  onPressed: () => _addTime(context, ref, m),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _MedInput {
  const _MedInput(this.name, this.dosage, this.instructions, this.schedules);
  final String name;
  final String dosage;
  final String? instructions;
  final List<MedSchedule> schedules;
}

/// Add or edit. Times are added here only when creating; later they are managed on the card.
class _MedicationDialog extends StatefulWidget {
  const _MedicationDialog({this.initial});

  final Medication? initial;

  @override
  State<_MedicationDialog> createState() => _MedicationDialogState();
}

class _MedicationDialogState extends State<_MedicationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _dosage = TextEditingController(text: widget.initial?.dosage);
  late final _instructions = TextEditingController(text: widget.initial?.instructions);
  final List<MedSchedule> _schedules = [];
  bool _timesMissing = false;

  bool get _creating => widget.initial == null;

  @override
  void dispose() {
    _name.dispose();
    _dosage.dispose();
    _instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) => (v == null || v.trim().isEmpty) ? l10n.errorRequired : null;
    return AlertDialog(
      title: Text(_creating ? l10n.addMedicine : l10n.editMedicine),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(controller: _name, decoration: InputDecoration(labelText: l10n.medicineName), validator: required),
              const SizedBox(height: 8),
              TextFormField(controller: _dosage, decoration: InputDecoration(labelText: l10n.dosage), validator: required),
              const SizedBox(height: 8),
              TextFormField(controller: _instructions, decoration: InputDecoration(labelText: l10n.instructionsOptional)),
              if (_creating) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in _schedules)
                      InputChip(
                        label: Text(describeSchedule(context, s)),
                        onDeleted: () => setState(() => _schedules.remove(s)),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add_alarm, size: 18),
                      label: Text(l10n.addTime),
                      onPressed: () async {
                        final s = await showScheduleDialog(context);
                        if (s != null) {
                          setState(() {
                            _schedules.add(s);
                            _timesMissing = false;
                          });
                        }
                      },
                    ),
                  ],
                ),
                if (_timesMissing)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(l10n.timeRequired, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () {
            final valid = _formKey.currentState!.validate();
            if (_creating && _schedules.isEmpty) setState(() => _timesMissing = true);
            if (!valid || (_creating && _schedules.isEmpty)) return;
            final note = _instructions.text.trim();
            Navigator.pop(
              context,
              _MedInput(_name.text.trim(), _dosage.text.trim(), note.isEmpty ? null : note, _schedules),
            );
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

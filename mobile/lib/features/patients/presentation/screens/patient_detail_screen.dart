import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router.dart';
import '../../../../core/error/failure.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../domain/entities/patient.dart';
import '../providers/patients_providers.dart';

/// One patient as the caregiver sees it: invitation code, medical profile and emergency contacts.
class PatientDetailScreen extends ConsumerWidget {
  const PatientDetailScreen({super.key, required this.patientId});

  final int patientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider(patientId));
    return Scaffold(
      appBar: AppBar(title: Text(profile.value?.fullName ?? l10n.medicalProfile)),
      body: profile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(asFailure(e).message(l10n)),
              const SizedBox(height: 12),
              OutlinedButton(onPressed: () => ref.invalidate(profileProvider(patientId)), child: Text(l10n.tryAgain)),
            ],
          ),
        ),
        data: (p) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _InviteCodeCard(patientId: patientId),
            const SizedBox(height: 16),
            for (final (icon, label, path) in [
              (Icons.medication, l10n.medicines, 'medications'),
              (Icons.today, l10n.dosesToday, 'doses'),
              (Icons.notifications_active, l10n.alerts, 'alerts'),
              (Icons.event, l10n.appointments, 'appointments'),
              (Icons.location_on, l10n.location, 'location'),
              (Icons.assessment, l10n.report, 'report'),
            ])
              Card(
                child: ListTile(
                  leading: Icon(icon),
                  title: Text(label),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('${Routes.caregiverHome}/patients/$patientId/$path'),
                ),
              ),
            const SizedBox(height: 16),
            _ProfileForm(profile: p),
            const SizedBox(height: 16),
            _ContactsCard(patientId: patientId),
          ],
        ),
      ),
    );
  }
}

class _InviteCodeCard extends ConsumerStatefulWidget {
  const _InviteCodeCard({required this.patientId});

  final int patientId;

  @override
  ConsumerState<_InviteCodeCard> createState() => _InviteCodeCardState();
}

class _InviteCodeCardState extends ConsumerState<_InviteCodeCard> {
  InviteCode? _code;
  bool _loading = false;

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _loading = true);
    final result = await ref.read(patientsRepositoryProvider).createInviteCode(widget.patientId);
    if (!mounted) return;
    setState(() => _loading = false);
    result.when(
      ok: (c) => setState(() => _code = c),
      err: (f) => messenger.showSnackBar(
        SnackBar(content: Text(f is ConflictFailure ? l10n.errorConflict : f.message(l10n))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.inviteCodeTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_code != null) ...[
              Row(
                children: [
                  SelectableText(_code!.code, style: theme.textTheme.headlineMedium?.copyWith(letterSpacing: 4)),
                  IconButton(
                    tooltip: l10n.copy,
                    icon: const Icon(Icons.copy),
                    onPressed: () => Clipboard.setData(ClipboardData(text: _code!.code)),
                  ),
                ],
              ),
              Text(l10n.inviteCodeHint),
              const SizedBox(height: 8),
            ],
            OutlinedButton(
              onPressed: _loading ? null : _generate,
              child: Text(_code == null ? l10n.generateCode : l10n.generateNewCode),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final PatientProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _dob = TextEditingController(text: widget.profile.dateOfBirth ?? '');
  late final _gender = TextEditingController(text: widget.profile.gender ?? '');
  late final _blood = TextEditingController(text: widget.profile.bloodType ?? '');
  late final _diagnosis = TextEditingController(text: widget.profile.diagnosis ?? '');
  late final _allergies = TextEditingController(text: widget.profile.allergies ?? '');
  late final _doctor = TextEditingController(text: widget.profile.doctorName ?? '');
  late final _doctorPhone = TextEditingController(text: widget.profile.doctorPhone ?? '');
  late final _notes = TextEditingController(text: widget.profile.notes ?? '');
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _dob, _gender, _blood, _diagnosis, _allergies, _doctor, _doctorPhone, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _orNull(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dob.text) ?? DateTime(now.year - 70),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) {
      _dob.text = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    final result = await ref.read(patientsRepositoryProvider).updateProfile(
          PatientProfile(
            id: widget.profile.id,
            fullName: _name.text.trim(),
            dateOfBirth: _orNull(_dob),
            gender: _orNull(_gender),
            bloodType: _orNull(_blood),
            diagnosis: _orNull(_diagnosis),
            allergies: _orNull(_allergies),
            doctorName: _orNull(_doctor),
            doctorPhone: _orNull(_doctorPhone),
            notes: _orNull(_notes),
          ),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    result.when(
      ok: (_) {
        ref.invalidate(profileProvider(widget.profile.id));
        messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      },
      err: (f) => messenger.showSnackBar(SnackBar(content: Text(f.message(l10n)))),
    );
  }

  Widget _field(TextEditingController c, String label, {int maxLines = 1, TextInputType? type}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: c,
          maxLines: maxLines,
          keyboardType: type,
          decoration: InputDecoration(labelText: label),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.medicalProfile, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l10n.patientName),
                validator: (v) => (v == null || v.trim().isEmpty) ? l10n.errorRequired : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dob,
                readOnly: true,
                onTap: _pickDate,
                decoration: InputDecoration(labelText: l10n.dateOfBirth, suffixIcon: const Icon(Icons.calendar_today)),
              ),
              const SizedBox(height: 12),
              _field(_gender, l10n.gender),
              _field(_blood, l10n.bloodType),
              _field(_diagnosis, l10n.diagnosis),
              _field(_allergies, l10n.allergies),
              _field(_doctor, l10n.doctorName),
              _field(_doctorPhone, l10n.doctorPhone, type: TextInputType.phone),
              _field(_notes, l10n.notes, maxLines: 3),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(l10n.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContactsCard extends ConsumerWidget {
  const _ContactsCard({required this.patientId});

  final int patientId;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final input = await showDialog<_ContactInput>(context: context, builder: (_) => const _ContactDialog());
    if (input == null) return;
    final result = await ref.read(patientsRepositoryProvider).addContact(
          patientId,
          name: input.name,
          phone: input.phone,
          relationship: input.relationship,
        );
    result.when(
      ok: (_) => ref.invalidate(contactsProvider(patientId)),
      err: (f) => messenger.showSnackBar(SnackBar(content: Text(f is ConflictFailure ? l10n.contactsLimit : f.message(l10n)))),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, EmergencyContact c) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref.read(patientsRepositoryProvider).deleteContact(patientId, c.id);
    result.when(
      ok: (_) => ref.invalidate(contactsProvider(patientId)),
      err: (f) => messenger.showSnackBar(SnackBar(content: Text(f.message(l10n)))),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final contacts = ref.watch(contactsProvider(patientId));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.emergencyContacts, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            contacts.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text(asFailure(e).message(l10n)),
              data: (list) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in list)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(c.name),
                      subtitle: Text([c.phone, if (c.relationship != null) c.relationship!].join(' · ')),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l10n.call,
                            icon: const Icon(Icons.call),
                            onPressed: () => launchUrl(Uri(scheme: 'tel', path: c.phone)),
                          ),
                          IconButton(
                            tooltip: l10n.delete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _delete(context, ref, c),
                          ),
                        ],
                      ),
                    ),
                  if (list.length < maxEmergencyContacts)
                    OutlinedButton.icon(
                      onPressed: () => _add(context, ref),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.addContact),
                    )
                  else
                    Text(l10n.contactsLimit),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactInput {
  const _ContactInput(this.name, this.phone, this.relationship);
  final String name;
  final String phone;
  final String? relationship;
}

class _ContactDialog extends StatefulWidget {
  const _ContactDialog();

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _relationship = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _relationship.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String? required(String? v) => (v == null || v.trim().isEmpty) ? l10n.errorRequired : null;
    return AlertDialog(
      title: Text(l10n.addContact),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(controller: _name, decoration: InputDecoration(labelText: l10n.contactName), validator: required),
            const SizedBox(height: 8),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.contactPhone),
              validator: required,
            ),
            const SizedBox(height: 8),
            TextFormField(controller: _relationship, decoration: InputDecoration(labelText: l10n.relationship)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            final rel = _relationship.text.trim();
            Navigator.pop(context, _ContactInput(_name.text.trim(), _phone.text.trim(), rel.isEmpty ? null : rel));
          },
          child: Text(l10n.add),
        ),
      ],
    );
  }
}

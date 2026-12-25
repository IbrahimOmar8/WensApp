import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../patients/presentation/providers/patients_providers.dart' show asFailure;
import '../providers/appointments_providers.dart';

/// FR-22: upcoming doctor appointments of a patient.
class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key, required this.patientId});

  final int patientId;

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final title = TextEditingController();
    final place = TextEditingController();
    DateTime? at;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(l10n.addAppointment),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(controller: title, decoration: InputDecoration(labelText: l10n.appointmentTitle)),
              const SizedBox(height: 12),
              TextField(controller: place, decoration: InputDecoration(labelText: l10n.appointmentPlace)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.event),
                label: Text(at == null
                    ? l10n.appointmentDateTime
                    : '${MaterialLocalizations.of(ctx).formatShortDate(at!)}  ${MaterialLocalizations.of(ctx).formatTimeOfDay(TimeOfDay.fromDateTime(at!))}'),
                onPressed: () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(context: ctx, initialDate: now, firstDate: now, lastDate: DateTime(now.year + 2));
                  if (d == null || !ctx.mounted) return;
                  final t = await showTimePicker(context: ctx, initialTime: const TimeOfDay(hour: 10, minute: 0));
                  if (t == null) return;
                  setState(() => at = DateTime(d.year, d.month, d.day, t.hour, t.minute));
                },
              ),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
              onPressed: () {
                if (title.text.trim().isEmpty || at == null) return;
                Navigator.pop(ctx, true);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    if (saved != true || at == null) return;
    if (at!.isBefore(DateTime.now())) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.appointmentInPast)));
      return;
    }
    final result = await ref
        .read(appointmentsRepositoryProvider)
        .create(patientId, title: title.text.trim(), dateTime: at!, place: place.text.trim());
    result.when(
      ok: (_) => ref.invalidate(appointmentsProvider(patientId)),
      err: (f) => messenger.showSnackBar(SnackBar(content: Text(f.message(l10n)))),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(appointmentsProvider(patientId));
    final loc = MaterialLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appointments)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.addAppointment),
      ),
      body: items.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(asFailure(e).message(l10n)),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => ref.invalidate(appointmentsProvider(patientId)), child: Text(l10n.tryAgain)),
          ]),
        ),
        data: (list) => list.isEmpty
            ? Center(child: Text(l10n.noAppointments))
            : ListView(
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  for (final a in list)
                    ListTile(
                      leading: const Icon(Icons.event),
                      title: Text(a.title),
                      subtitle: Text(
                        '${loc.formatShortDate(a.dateTime)}  ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(a.dateTime))}'
                        '${a.place == null ? '' : '\n${a.place}'}',
                      ),
                      isThreeLine: a.place != null,
                      trailing: IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final r = await ref.read(appointmentsRepositoryProvider).delete(a.id);
                          r.when(
                            ok: (_) => ref.invalidate(appointmentsProvider(patientId)),
                            err: (f) => messenger.showSnackBar(SnackBar(content: Text(f.message(l10n)))),
                          );
                        },
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

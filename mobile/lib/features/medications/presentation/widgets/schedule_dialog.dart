import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/medication.dart';

TimeOfDay parseTime(String hhmm) {
  final parts = hhmm.split(':');
  return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
}

String formatHm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Short name of a weekday (1 = Monday ... 7 = Sunday) in the current language.
String weekdayName(BuildContext context, int weekday) =>
    DateFormat.E(Localizations.localeOf(context).toString()).format(DateTime(2024, 1, weekday));

/// Text for a schedule such as "08:00" or "08:00 · Mon, Wed".
String describeSchedule(BuildContext context, MedSchedule s) {
  final time = MaterialLocalizations.of(context).formatTimeOfDay(parseTime(s.time));
  if (s.everyDay) return time;
  final days = (s.days.toList()..sort()).map((d) => weekdayName(context, d)).join(', ');
  return '$time · $days';
}

/// Asks for a time and the weekdays. Returns null when cancelled.
Future<MedSchedule?> showScheduleDialog(BuildContext context) =>
    showDialog<MedSchedule>(context: context, builder: (_) => const _ScheduleDialog());

class _ScheduleDialog extends StatefulWidget {
  const _ScheduleDialog();

  @override
  State<_ScheduleDialog> createState() => _ScheduleDialogState();
}

class _ScheduleDialogState extends State<_ScheduleDialog> {
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  final Set<int> _days = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.addTime),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            icon: const Icon(Icons.access_time),
            label: Text(MaterialLocalizations.of(context).formatTimeOfDay(_time)),
            onPressed: () async {
              final picked = await showTimePicker(context: context, initialTime: _time);
              if (picked != null) setState(() => _time = picked);
            },
          ),
          const SizedBox(height: 16),
          Text(_days.isEmpty ? l10n.everyDay : l10n.selectedDays),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (var d = 1; d <= 7; d++)
                FilterChip(
                  label: Text(weekdayName(context, d)),
                  selected: _days.contains(d),
                  onSelected: (on) => setState(() => on ? _days.add(d) : _days.remove(d)),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, MedSchedule(time: formatHm(_time), days: Set.of(_days))),
          child: Text(l10n.add),
        ),
      ],
    );
  }
}

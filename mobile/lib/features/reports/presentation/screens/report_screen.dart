import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../../../patients/presentation/providers/patients_providers.dart' show asFailure;
import '../../data/adherence_pdf.dart';
import '../providers/reports_providers.dart';

/// FR-28, FR-29: adherence of the last 7 or 30 days, with a PDF to share with the doctor.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, required this.patientId});

  final int patientId;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final report = ref.watch(adherenceProvider((widget.patientId, _days)));
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.report),
        actions: [
          IconButton(
            tooltip: l10n.sharePdf,
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: report.value == null
                ? null
                : () async => Printing.sharePdf(bytes: await buildAdherencePdf(report.value!), filename: 'wens-report.pdf'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 7, label: Text(l10n.last7Days)),
              ButtonSegment(value: 30, label: Text(l10n.last30Days)),
            ],
            selected: {_days},
            onSelectionChanged: (s) => setState(() => _days = s.first),
          ),
          const SizedBox(height: 16),
          report.when(
            loading: () => const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())),
            error: (e, _) => Text(asFailure(e).message(l10n)),
            data: (r) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Text('${r.percent}%', style: Theme.of(context).textTheme.displayMedium)),
                Center(child: Text('${l10n.doseStatusTaken} ${r.totals.taken} · ${l10n.doseStatusSkipped} ${r.totals.skipped} · ${l10n.doseStatusMissed} ${r.totals.missed}')),
                const SizedBox(height: 16),
                Text(l10n.medicines, style: Theme.of(context).textTheme.titleMedium),
                for (final m in r.medications)
                  ListTile(
                    dense: true,
                    title: Text('${m.name} · ${m.dosage}'),
                    subtitle: LinearProgressIndicator(value: m.percent / 100),
                    trailing: Text('${m.percent}%'),
                  ),
                if (r.medications.isEmpty) Text(l10n.noReportData),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

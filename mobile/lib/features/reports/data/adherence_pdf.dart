import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/adherence_report.dart';

String _d(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// FR-29: the report as a PDF for the doctor. Text is English because the default PDF font has no Arabic glyphs.
Future<Uint8List> buildAdherencePdf(AdherenceReport r) async {
  final doc = pw.Document(title: 'Wens adherence report');
  pw.Widget table(List<String> head, List<List<String>> rows) => pw.TableHelper.fromTextArray(
        headers: head,
        data: rows,
        headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        headerDecoration: const pw.BoxDecoration(color: PdfColors.blue50),
        cellAlignment: pw.Alignment.centerLeft,
      );
  doc.addPage(pw.MultiPage(
    build: (_) => [
      pw.Text('Medication adherence report', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 6),
      pw.Text('${r.patientName}   ${_d(r.from)} to ${_d(r.to)}'),
      pw.SizedBox(height: 12),
      pw.Text('${r.percent}%', style: pw.TextStyle(fontSize: 36, fontWeight: pw.FontWeight.bold)),
      pw.Text('Taken ${r.totals.taken}, skipped ${r.totals.skipped}, missed ${r.totals.missed}'),
      pw.SizedBox(height: 16),
      pw.Text('By medicine', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
      table(['Medicine', 'Taken', 'Skipped', 'Missed', '%'], [
        for (final m in r.medications)
          ['${m.name} ${m.dosage}', '${m.counts.taken}', '${m.counts.skipped}', '${m.counts.missed}', '${m.percent}%'],
      ]),
      pw.SizedBox(height: 16),
      pw.Text('By day', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
      table(['Day', 'Taken', 'Skipped', 'Missed', '%'], [
        for (final d in r.days) [_d(d.date), '${d.counts.taken}', '${d.counts.skipped}', '${d.counts.missed}', '${d.percent}%'],
      ]),
    ],
  ));
  return doc.save();
}

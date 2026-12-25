import 'package:flutter_test/flutter_test.dart';
import 'package:wens_mobile/features/reports/data/adherence_pdf.dart';
import 'package:wens_mobile/features/reports/data/reports_repository_impl.dart';

import '../../support/fake_location.dart';

void main() {
  test('the report PDF is a real PDF document', () async {
    final bytes = await buildAdherencePdf(sampleReport);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(bytes.length, greaterThan(1000));
  });

  test('the server report is parsed', () {
    final r = reportFromJson({
      'patientName': 'Mona',
      'from': '2030-01-01',
      'to': '2030-01-07',
      'totals': {'taken': 6, 'skipped': 1, 'missed': 1},
      'percent': 75,
      'medications': [
        {'medicationId': 9, 'name': 'Donepezil', 'dosage': '5 mg', 'counts': {'taken': 6, 'skipped': 1, 'missed': 1}, 'percent': 75},
      ],
      'days': [
        {'date': '2030-01-01', 'counts': {'taken': 1, 'skipped': 0, 'missed': 1}, 'percent': 50},
      ],
    });
    expect(r.patientName, 'Mona');
    expect(r.medications.single.counts.taken, 6);
    expect(r.days.single.date, DateTime(2030, 1, 1));
  });
}

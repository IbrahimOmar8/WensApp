import 'package:dio/dio.dart';

import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/network/dio_error_mapper.dart';
import '../domain/adherence_report.dart';

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DoseCounts _counts(Map<String, dynamic> j) => DoseCounts(
      taken: (j['taken'] as num).toInt(),
      skipped: (j['skipped'] as num).toInt(),
      missed: (j['missed'] as num).toInt(),
    );

AdherenceReport reportFromJson(Map<String, dynamic> j) => AdherenceReport(
      patientName: j['patientName'] as String,
      from: DateTime.parse(j['from'] as String),
      to: DateTime.parse(j['to'] as String),
      totals: _counts(j['totals'] as Map<String, dynamic>),
      percent: (j['percent'] as num).toInt(),
      medications: [
        for (final m in j['medications'] as List<dynamic>)
          MedicationAdherence(
            name: (m as Map<String, dynamic>)['name'] as String,
            dosage: m['dosage'] as String,
            counts: _counts(m['counts'] as Map<String, dynamic>),
            percent: (m['percent'] as num).toInt(),
          ),
      ],
      days: [
        for (final d in j['days'] as List<dynamic>)
          DayAdherence(
            date: DateTime.parse((d as Map<String, dynamic>)['date'] as String),
            counts: _counts(d['counts'] as Map<String, dynamic>),
            percent: (d['percent'] as num).toInt(),
          ),
      ],
    );

class ReportsRepositoryImpl implements ReportsRepository {
  ReportsRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<Result<AdherenceReport>> adherence(int patientId, {required DateTime from, required DateTime to}) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        '/api/patients/$patientId/reports/adherence',
        queryParameters: {'from': _day(from), 'to': _day(to)},
      );
      return Ok(reportFromJson(r.data!));
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on Object catch (e) {
      return Err(ServerFailure(e.toString()));
    }
  }
}

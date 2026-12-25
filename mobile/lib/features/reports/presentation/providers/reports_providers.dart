import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../data/reports_repository_impl.dart';
import '../../domain/adherence_report.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>((ref) => ReportsRepositoryImpl(ref.watch(dioProvider)));

/// (patient id, number of days up to today)
final adherenceProvider = FutureProvider.family<AdherenceReport, (int, int)>((ref, args) async {
  final (patientId, days) = args;
  final to = DateTime.now();
  final from = to.subtract(Duration(days: days - 1));
  final result = await ref.watch(reportsRepositoryProvider).adherence(patientId, from: from, to: to);
  return result.when(ok: (v) => v, err: (f) => throw f);
});

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../data/alerts_repository_impl.dart';
import '../../domain/entities/alert.dart';
import '../../domain/repositories/alerts_repository.dart';

final alertsRepositoryProvider = Provider<AlertsRepository>((ref) => AlertsRepositoryImpl(ref.watch(dioProvider)));

final alertsProvider = FutureProvider.family<List<Alert>, int>((ref, patientId) async {
  final result = await ref.watch(alertsRepositoryProvider).list(patientId);
  return result.when(ok: (v) => v, err: (f) => throw f);
});

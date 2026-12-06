import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../../../../core/providers.dart';
import '../../data/datasources/medications_remote_data_source.dart';
import '../../data/repositories/medications_repository_impl.dart';
import '../../domain/entities/medication.dart';
import '../../domain/repositories/medications_repository.dart';

final medicationsRepositoryProvider = Provider<MedicationsRepository>(
  (ref) => MedicationsRepositoryImpl(MedicationsRemoteDataSource(ref.watch(dioProvider))),
);

T _unwrap<T>(Result<T> result) => result.when(ok: (v) => v, err: (f) => throw f);

/// Active medicines of a patient, with their schedules.
final medicationsProvider = FutureProvider.family<List<Medication>, int>(
  (ref, patientId) async => _unwrap(await ref.watch(medicationsRepositoryProvider).list(patientId)),
);

/// The doses of today for a patient (FR-13).
final todayDosesProvider = FutureProvider.family<List<Dose>, int>(
  (ref, patientId) async => _unwrap(await ref.watch(medicationsRepositoryProvider).doses(patientId)),
);

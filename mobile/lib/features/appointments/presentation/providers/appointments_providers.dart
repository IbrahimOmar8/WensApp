import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../data/appointments_repository_impl.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointments_repository.dart';

final appointmentsRepositoryProvider =
    Provider<AppointmentsRepository>((ref) => AppointmentsRepositoryImpl(ref.watch(dioProvider)));

final appointmentsProvider = FutureProvider.family<List<Appointment>, int>((ref, patientId) async {
  final result = await ref.watch(appointmentsRepositoryProvider).upcoming(patientId);
  return result.when(ok: (v) => v, err: (f) => throw f);
});

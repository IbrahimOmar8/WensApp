import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/result.dart';
import '../../../../core/providers.dart';
import '../../data/datasources/patients_remote_data_source.dart';
import '../../data/repositories/patients_repository_impl.dart';
import '../../domain/entities/patient.dart';
import '../../domain/repositories/patients_repository.dart';

final patientsRepositoryProvider = Provider<PatientsRepository>(
  (ref) => PatientsRepositoryImpl(PatientsRemoteDataSource(ref.watch(dioProvider))),
);

/// Unwraps a [Result] for providers: a failure becomes the error state.
T _unwrap<T>(Result<T> result) => result.when(ok: (v) => v, err: (f) => throw f);

/// Patients of the logged-in caregiver.
final patientsProvider = AsyncNotifierProvider<PatientsController, List<Patient>>(PatientsController.new);

class PatientsController extends AsyncNotifier<List<Patient>> {
  @override
  Future<List<Patient>> build() async => _unwrap(await ref.watch(patientsRepositoryProvider).listPatients());

  Future<Result<Patient>> create(String fullName) async {
    final result = await ref.read(patientsRepositoryProvider).createPatient(fullName);
    if (result case Ok<Patient>()) ref.invalidateSelf();
    return result;
  }
}

/// The profile linked to the logged-in patient device. Data(null) means "not linked yet".
final myPatientProvider = AsyncNotifierProvider<MyPatientController, Patient?>(MyPatientController.new);

class MyPatientController extends AsyncNotifier<Patient?> {
  @override
  Future<Patient?> build() async => _unwrap(await ref.watch(patientsRepositoryProvider).myPatient());

  Future<Result<Patient>> link(String code) async {
    final result = await ref.read(patientsRepositoryProvider).link(code);
    if (result case Ok<Patient>(:final value)) state = AsyncData(value);
    return result;
  }
}

final profileProvider = FutureProvider.family<PatientProfile, int>(
  (ref, id) async => _unwrap(await ref.watch(patientsRepositoryProvider).getProfile(id)),
);

final contactsProvider = FutureProvider.family<List<EmergencyContact>, int>(
  (ref, id) async => _unwrap(await ref.watch(patientsRepositoryProvider).contacts(id)),
);

/// Message for a provider error: only a [Failure] has a localized text.
Failure asFailure(Object error) => error is Failure ? error : ServerFailure(error.toString());

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wens_mobile/app/app.dart';
import 'package:wens_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:wens_mobile/features/medications/domain/entities/medication.dart';
import 'package:wens_mobile/features/medications/presentation/providers/medications_providers.dart';
import 'package:wens_mobile/features/patients/domain/entities/patient.dart';
import 'package:wens_mobile/features/patients/presentation/providers/patients_providers.dart';

import 'package:wens_mobile/features/reminders/presentation/providers/reminders_providers.dart';

import '../../support/fake_location.dart';
import '../../support/fake_medications.dart';
import '../../support/fake_reminders.dart';
import '../../support/fake_patients.dart';
import '../../support/fakes.dart';

Future<void> _pump(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  required FakePatientsRepository patients,
  required FakeMedicationsRepository meds,
}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        patientsRepositoryProvider.overrideWithValue(patients),
        medicationsRepositoryProvider.overrideWithValue(meds),
        reminderSchedulerProvider.overrideWithValue(RecordingScheduler()),
        pendingActionsStoreProvider.overrideWithValue(MemoryPendingStore()),
        ...locationOverrides(),
      ],
      child: const WensApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('caregiver sees the medicines of a patient and can delete one', (tester) async {
    final meds = FakeMedicationsRepository(medications: [
      const Medication(
        id: 1,
        name: 'Donepezil',
        dosage: '5 mg',
        instructions: 'After breakfast',
        schedules: [MedSchedule(id: 10, time: '08:00')],
      ),
    ]);
    final patients = FakePatientsRepository(patients: [const Patient(id: 7, fullName: 'Laila Samy', linked: false)]);
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), patients: patients, meds: meds);

    await tester.tap(find.text('Laila Samy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medicines'));
    await tester.pumpAndSettle();

    expect(find.text('Donepezil · 5 mg'), findsOneWidget);
    expect(find.text('After breakfast'), findsOneWidget);
    expect(find.text('8:00 AM'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(find.text('Delete Donepezil?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Donepezil · 5 mg'), findsNothing);
    expect(find.textContaining('No medicines yet'), findsOneWidget);
  });

  testWidgets('a medicine needs at least one time', (tester) async {
    final meds = FakeMedicationsRepository();
    final patients = FakePatientsRepository(patients: [const Patient(id: 7, fullName: 'Laila Samy', linked: false)]);
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), patients: patients, meds: meds);

    await tester.tap(find.text('Laila Samy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medicines'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add medicine'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Medicine name'), 'Vitamin D');
    await tester.enterText(find.widgetWithText(TextFormField, 'Dose (for example 5 mg)'), '1 tablet');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Add at least one time'), findsOneWidget);
    expect(meds.medications, isEmpty);
  });

  testWidgets('patient sees today doses with the next one highlighted', (tester) async {
    final today = DateTime.now();
    DateTime at(int h) => DateTime(today.year, today.month, today.day, h);
    final meds = FakeMedicationsRepository(doses: [
      Dose(id: 1, medicationName: 'Donepezil', dosage: '5 mg', scheduledAt: at(8), status: DoseStatus.taken),
      Dose(id: 2, medicationName: 'Memantine', dosage: '10 mg', scheduledAt: at(14), status: DoseStatus.pending),
      Dose(id: 3, medicationName: 'Vitamin D', dosage: '1 tablet', scheduledAt: at(20), status: DoseStatus.pending),
    ]);
    final patients = FakePatientsRepository(myLinked: const Patient(id: 1, fullName: 'Hassan Ali', linked: true));
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), patients: patients, meds: meds);

    expect(find.text('Today'), findsOneWidget);
    expect(find.textContaining('Donepezil'), findsOneWidget);
    expect(find.text('Taken'), findsOneWidget);
    expect(find.text('10 mg · Next'), findsOneWidget);
    expect(find.text('1 tablet'), findsOneWidget);
  });

  testWidgets('patient with no doses sees an empty message', (tester) async {
    final patients = FakePatientsRepository(myLinked: const Patient(id: 1, fullName: 'Hassan Ali', linked: true));
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), patients: patients, meds: FakeMedicationsRepository());
    expect(find.text('No medicines today.'), findsOneWidget);
  });
}

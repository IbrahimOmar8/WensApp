import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wens_mobile/app/app.dart';
import 'package:wens_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:wens_mobile/features/patients/domain/entities/patient.dart';
import 'package:wens_mobile/features/patients/presentation/providers/patients_providers.dart';

import 'package:wens_mobile/features/medications/presentation/providers/medications_providers.dart';

import '../../support/fake_location.dart';
import '../../support/fake_medications.dart';
import '../../support/fake_reminders.dart';
import '../../support/fake_patients.dart';
import '../../support/fakes.dart';

Future<void> _pump(WidgetTester tester, {required FakeAuthRepository auth, required FakePatientsRepository patients, FakeMedicationsRepository? meds}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        patientsRepositoryProvider.overrideWithValue(patients),
        medicationsRepositoryProvider.overrideWithValue(meds ?? FakeMedicationsRepository()),
        ...locationOverrides(),
        ...reminderOverrides(),
      ],
      child: const WensApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('caregiver', () {
    testWidgets('sees an empty state and can add a patient', (tester) async {
      final patients = FakePatientsRepository();
      await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), patients: patients);

      expect(find.text('Add your patient to start.'), findsOneWidget);

      await tester.tap(find.text('Add patient'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Hassan Ali');
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();

      expect(find.text('Hassan Ali'), findsOneWidget);
      expect(find.text('Device not linked'), findsOneWidget);
    });

    testWidgets('opens a patient, generates an invitation code and adds a contact', (tester) async {
      // The detail screen has grown with the shortcuts of Sprint 3 and 4, so use a tall screen.
      tester.view.physicalSize = const Size(900, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final patients = FakePatientsRepository(
        patients: [const Patient(id: 7, fullName: 'Laila Samy', linked: false)],
      );
      await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), patients: patients);

      await tester.tap(find.text('Laila Samy'));
      await tester.pumpAndSettle();
      expect(find.text('Medical profile'), findsOneWidget);

      await tester.tap(find.text('Generate code'));
      await tester.pumpAndSettle();
      expect(find.text('123456'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Add contact'), 300, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Add contact'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Mona');
      await tester.enterText(find.widgetWithText(TextFormField, 'Phone'), '01000000000');
      await tester.tap(find.widgetWithText(FilledButton, 'Add'));
      await tester.pumpAndSettle();

      expect(find.text('Mona'), findsOneWidget);
    });
  });

  group('patient device', () {
    testWidgets('asks for the code until the device is linked', (tester) async {
      final patients = FakePatientsRepository();
      await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), patients: patients);

      expect(find.text('Link this device'), findsOneWidget);

      // The code must have 6 digits.
      await tester.enterText(find.byType(TextFormField), '12');
      await tester.tap(find.widgetWithText(FilledButton, 'Link'));
      await tester.pump();
      expect(find.text('Enter the 6 digits'), findsOneWidget);
      expect(patients.linkCalls, 0);

      // A wrong code shows an error.
      await tester.enterText(find.byType(TextFormField), '000000');
      await tester.tap(find.widgetWithText(FilledButton, 'Link'));
      await tester.pumpAndSettle();
      expect(find.text('The code is wrong or has expired'), findsOneWidget);
      expect(find.text('Link this device'), findsOneWidget);

      // The right code opens the patient home.
      await tester.enterText(find.byType(TextFormField), '123456');
      await tester.tap(find.widgetWithText(FilledButton, 'Link'));
      await tester.pumpAndSettle();
      expect(find.text('Link this device'), findsNothing);
      expect(find.text('Hello, Hassan Ali'), findsOneWidget);
    });
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

Future<FakeAuthRepository> _pumpApp(WidgetTester tester, {FakeAuthRepository? repo}) async {
  final fake = repo ?? FakeAuthRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(fake),
        medicationsRepositoryProvider.overrideWithValue(FakeMedicationsRepository()),
        ...locationOverrides(),
        ...reminderOverrides(),
        patientsRepositoryProvider.overrideWithValue(
          FakePatientsRepository(myLinked: const Patient(id: 1, fullName: 'Hassan Ali', linked: true)),
        ),
      ],
      child: const WensApp(),
    ),
  );
  await tester.pumpAndSettle();
  return fake;
}

void main() {
  testWidgets('starts on the login screen when nobody is logged in', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
  });

  testWidgets('shows validation errors and does not call the repository', (tester) async {
    final repo = await _pumpApp(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsNothing);
    expect(find.text('This field is required'), findsNWidgets(2));
    expect(repo.loginCalls, 0);
  });

  testWidgets('wrong password shows an error and stays on the login screen', (tester) async {
    await _pumpApp(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'sara@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'wrong-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Wrong email or password'), findsOneWidget);
    expect(find.text('Care dashboard'), findsNothing);
  });

  testWidgets('a caregiver who logs in lands on the caregiver home screen', (tester) async {
    await _pumpApp(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'sara@example.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Care dashboard'), findsOneWidget);
    expect(find.text('Hello, Sara Ali'), findsOneWidget);
  });

  testWidgets('a saved patient session opens the patient home screen', (tester) async {
    await _pumpApp(tester, repo: FakeAuthRepository(savedUser: patientUser));

    expect(find.text('My medicines'), findsOneWidget);
    expect(find.text('Hello, Hassan Ali'), findsOneWidget);
  });

  testWidgets('logout returns to the login screen', (tester) async {
    await _pumpApp(tester, repo: FakeAuthRepository(savedUser: caregiverUser));

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    expect(find.text('Email'), findsOneWidget);
  });
}

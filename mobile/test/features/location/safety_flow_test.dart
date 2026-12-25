import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wens_mobile/app/app.dart';
import 'package:wens_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:wens_mobile/features/location/domain/location.dart';
import 'package:wens_mobile/features/medications/presentation/providers/medications_providers.dart';
import 'package:wens_mobile/features/patients/domain/entities/patient.dart';
import 'package:wens_mobile/features/patients/presentation/providers/patients_providers.dart';

import '../../support/fake_location.dart';
import '../../support/fake_medications.dart';
import '../../support/fake_patients.dart';
import '../../support/fake_reminders.dart';
import '../../support/fakes.dart';

Future<void> _pump(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  FakePatientsRepository? patients,
  FakeLocationRepository? repo,
  FakeDeviceLocation? device,
  MemoryConsentStore? consent,
}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        patientsRepositoryProvider.overrideWithValue(
          patients ?? FakePatientsRepository(myLinked: const Patient(id: 1, fullName: 'Hassan Ali', linked: true)),
        ),
        medicationsRepositoryProvider.overrideWithValue(FakeMedicationsRepository()),
        ...reminderOverrides(),
        ...locationOverrides(repo: repo, device: device, consent: consent),
      ],
      child: const WensApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('first launch asks for consent; agreeing sends the location', (tester) async {
    final repo = FakeLocationRepository();
    final consent = MemoryConsentStore();
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), repo: repo, consent: consent);

    expect(find.text('Share your location?'), findsOneWidget);
    await tester.tap(find.text('Agree'));
    await tester.pumpAndSettle();

    expect(consent.value, isTrue);
    expect(repo.sent.single.latitude, 30.0444);
  });

  testWidgets('refusing consent sends nothing and the question is not asked again', (tester) async {
    final repo = FakeLocationRepository();
    final consent = MemoryConsentStore();
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), repo: repo, consent: consent);
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(consent.value, isFalse);
    expect(repo.sent, isEmpty);

    // a second start finds the answer and stays silent
    await tester.pumpWidget(const SizedBox());
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), repo: repo, consent: consent);
    expect(find.text('Share your location?'), findsNothing);
  });

  testWidgets('holding the SOS button for 3 seconds sends the alert with the position', (tester) async {
    final repo = FakeLocationRepository();
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), repo: repo);

    final button = find.text('Hold for 3 seconds to ask for help');
    final gesture = await tester.startGesture(tester.getCenter(button));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Keep holding...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(repo.sosCalls, hasLength(1));
    expect(repo.sosCalls.single?.longitude, 31.2357);
    expect(find.text('Help is on the way. Your family was alerted.'), findsOneWidget);
  });

  testWidgets('a short press does not send an SOS', (tester) async {
    final repo = FakeLocationRepository();
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), repo: repo);

    final gesture = await tester.startGesture(tester.getCenter(find.text('Hold for 3 seconds to ask for help')));
    await tester.pump(const Duration(seconds: 1));
    await gesture.up();
    await tester.pump(const Duration(seconds: 5));
    expect(repo.sosCalls, isEmpty);
  });

  testWidgets('SOS still goes out when there is no GPS fix', (tester) async {
    final repo = FakeLocationRepository();
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), repo: repo, device: FakeDeviceLocation(null));

    final gesture = await tester.startGesture(tester.getCenter(find.text('Hold for 3 seconds to ask for help')));
    await tester.pump(const Duration(seconds: 4));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(repo.sosCalls, [null]);
  });

  testWidgets('caregiver sees the last location of a patient', (tester) async {
    final repo = FakeLocationRepository(
      last: GeoPoint(latitude: 30.0444, longitude: 31.2357, batteryLevel: 64, recordedAt: DateTime(2030, 1, 1, 10, 30)),
    );
    await _pump(
      tester,
      auth: FakeAuthRepository(savedUser: caregiverUser),
      patients: FakePatientsRepository(patients: [const Patient(id: 7, fullName: 'Laila Samy', linked: true)]),
      repo: repo,
    );
    await tester.tap(find.text('Laila Samy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Location'));
    await tester.pumpAndSettle();

    expect(find.text('30.04440, 31.23570'), findsOneWidget);
    expect(find.text('Battery: 64%'), findsOneWidget);
  });

  testWidgets('caregiver sees a message when no location exists yet', (tester) async {
    await _pump(
      tester,
      auth: FakeAuthRepository(savedUser: caregiverUser),
      patients: FakePatientsRepository(patients: [const Patient(id: 7, fullName: 'Laila Samy', linked: true)]),
    );
    await tester.tap(find.text('Laila Samy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Location'));
    await tester.pumpAndSettle();
    expect(find.text('The patient device has not sent a location yet.'), findsOneWidget);
  });

  testWidgets('caregiver opens the adherence report', (tester) async {
    await _pump(
      tester,
      auth: FakeAuthRepository(savedUser: caregiverUser),
      patients: FakePatientsRepository(patients: [const Patient(id: 7, fullName: 'Laila Samy', linked: true)]),
    );
    await tester.tap(find.text('Laila Samy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    expect(find.text('75%'), findsWidgets);
    expect(find.text('Donepezil · 5 mg'), findsOneWidget);
  });
}

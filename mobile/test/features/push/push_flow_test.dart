import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wens_mobile/app/app.dart';
import 'package:wens_mobile/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:wens_mobile/features/appointments/presentation/providers/appointments_providers.dart';
import 'package:wens_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:wens_mobile/features/medications/presentation/providers/medications_providers.dart';
import 'package:wens_mobile/features/patients/domain/entities/patient.dart';
import 'package:wens_mobile/features/patients/presentation/providers/patients_providers.dart';
import 'package:wens_mobile/features/push/domain/push.dart';
import 'package:wens_mobile/features/push/presentation/providers/push_providers.dart';

import '../../support/fake_alerts_appointments.dart';
import '../../support/fake_location.dart';
import '../../support/fake_medications.dart';
import '../../support/fake_patients.dart';
import '../../support/fake_push.dart';
import '../../support/fake_reminders.dart';
import '../../support/fakes.dart';

Future<void> _pump(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  required FakePushMessaging push,
  required FakeDevicesRepository devices,
}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        patientsRepositoryProvider.overrideWithValue(
          FakePatientsRepository(patients: [const Patient(id: 7, fullName: 'Laila Samy', linked: true)]),
        ),
        medicationsRepositoryProvider.overrideWithValue(FakeMedicationsRepository()),
        pushMessagingProvider.overrideWithValue(push),
        devicesRepositoryProvider.overrideWithValue(devices),
        alertsRepositoryProvider.overrideWithValue(FakeAlertsRepository([])),
        appointmentsRepositoryProvider.overrideWithValue(FakeAppointmentsRepository()),
        ...reminderOverrides(),
        ...locationOverrides(),
      ],
      child: const WensApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the token is sent to the server after login and on refresh', (tester) async {
    final push = FakePushMessaging();
    final devices = FakeDevicesRepository();
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), push: push, devices: devices);

    expect(devices.registered, ['token-1']);
    push.refresh.add('token-2');
    await tester.pumpAndSettle();
    expect(devices.registered, ['token-1', 'token-2']);
  });

  testWidgets('without a Firebase configuration nothing is registered and the app works', (tester) async {
    final devices = FakeDevicesRepository();
    await _pump(
      tester,
      auth: FakeAuthRepository(savedUser: caregiverUser),
      push: FakePushMessaging(configured: false),
      devices: devices,
    );
    expect(devices.registered, isEmpty);
    expect(find.text('Laila Samy'), findsOneWidget);
  });

  testWidgets('logout removes the token from the server', (tester) async {
    final devices = FakeDevicesRepository();
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), push: FakePushMessaging(), devices: devices);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    expect(devices.unregistered, ['token-1']);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('a message that arrives while the app is open is shown and opens the alerts', (tester) async {
    final push = FakePushMessaging();
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), push: push, devices: FakeDevicesRepository());

    push.foreground.add(const PushMessage(type: 'SOS', patientId: 7, title: 'SOS', body: 'Hassan needs help'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hassan needs help'), findsOneWidget);

    await tester.tap(find.text('Open alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Alerts'), findsWidgets);
  });

  testWidgets('tapping a notification opens the alerts of that patient', (tester) async {
    final push = FakePushMessaging();
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), push: push, devices: FakeDevicesRepository());

    push.taps.add(const PushMessage(type: 'MISSED_DOSE', patientId: 7));
    await tester.pumpAndSettle();
    expect(find.text('Alerts'), findsWidgets);
    expect(find.text('Laila Samy'), findsNothing);
  });

  testWidgets('a notification that launched the app opens the alerts too', (tester) async {
    final push = FakePushMessaging(launch: const PushMessage(type: 'SOS', patientId: 7));
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), push: push, devices: FakeDevicesRepository());
    expect(find.text('Laila Samy'), findsNothing);
    expect(find.text('Alerts'), findsWidgets);
  });

  test('push data is parsed', () {
    final m = PushMessage.fromData({'type': 'SOS', 'patientId': '12'}, title: 't');
    expect(m.isSos, isTrue);
    expect(m.patientId, 12);
    expect(PushMessage.fromData({}).patientId, isNull);
  });
}

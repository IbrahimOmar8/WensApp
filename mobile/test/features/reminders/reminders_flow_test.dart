import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wens_mobile/app/app.dart';
import 'package:wens_mobile/core/error/failure.dart';
import 'package:wens_mobile/features/alerts/domain/entities/alert.dart';
import 'package:wens_mobile/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:wens_mobile/features/appointments/domain/entities/appointment.dart';
import 'package:wens_mobile/features/appointments/presentation/providers/appointments_providers.dart';
import 'package:wens_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:wens_mobile/features/medications/domain/entities/medication.dart';
import 'package:wens_mobile/features/medications/presentation/providers/medications_providers.dart';
import 'package:wens_mobile/features/patients/domain/entities/patient.dart';
import 'package:wens_mobile/features/patients/presentation/providers/patients_providers.dart';
import 'package:wens_mobile/features/reminders/presentation/providers/reminders_providers.dart';

import 'package:wens_mobile/features/reminders/domain/pending_dose_action.dart';
import '../../support/fake_alerts_appointments.dart';
import '../../support/fake_location.dart';
import '../../support/fake_medications.dart';
import '../../support/fake_patients.dart';
import '../../support/fake_reminders.dart';
import '../../support/fakes.dart';

Future<void> _pump(
  WidgetTester tester, {
  required FakeAuthRepository auth,
  required FakePatientsRepository patients,
  FakeMedicationsRepository? meds,
  FakeAlertsRepository? alerts,
  FakeAppointmentsRepository? appointments,
  MemoryPendingStore? store,
  RecordingScheduler? scheduler,
}) async {
  tester.view.physicalSize = const Size(900, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        patientsRepositoryProvider.overrideWithValue(patients),
        medicationsRepositoryProvider.overrideWithValue(meds ?? FakeMedicationsRepository()),
        alertsRepositoryProvider.overrideWithValue(alerts ?? FakeAlertsRepository([])),
        appointmentsRepositoryProvider.overrideWithValue(appointments ?? FakeAppointmentsRepository()),
        reminderSchedulerProvider.overrideWithValue(scheduler ?? RecordingScheduler()),
        pendingActionsStoreProvider.overrideWithValue(store ?? MemoryPendingStore()),
        ...locationOverrides(),
      ],
      child: const WensApp(),
    ),
  );
  await tester.pumpAndSettle();
}

DateTime _at(int h) {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day, h);
}

FakeMedicationsRepository _twoDoses() => FakeMedicationsRepository(doses: [
      Dose(id: 2, medicationName: 'Memantine', dosage: '10 mg', scheduledAt: _at(23), status: DoseStatus.pending),
      Dose(id: 3, medicationName: 'Vitamin D', dosage: '1 tablet', scheduledAt: _at(23), status: DoseStatus.missed),
    ]);

final _linked = FakePatientsRepository(myLinked: const Patient(id: 1, fullName: 'Hassan Ali', linked: true));
FakePatientsRepository _patientsOfCaregiver() =>
    FakePatientsRepository(patients: [const Patient(id: 7, fullName: 'Laila Samy', linked: true)]);

void main() {
  testWidgets('patient taps a pending dose, presses "I took it" and the dose is taken', (tester) async {
    final meds = _twoDoses();
    final scheduler = RecordingScheduler();
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), patients: _linked, meds: meds, scheduler: scheduler);
    expect(scheduler.calls, contains('sync:2'));

    await tester.tap(find.textContaining('Memantine'));
    await tester.pumpAndSettle();
    expect(find.text('Time for your medicine'), findsOneWidget);

    await tester.tap(find.text('I took it'));
    await tester.pumpAndSettle();

    expect(meds.actions, [(2, DoseAction.taken)]);
    expect(find.text('Done.'), findsOneWidget);
    expect(scheduler.calls, contains('cancel:2'));
    expect(find.text('Time for your medicine'), findsNothing);
  });

  testWidgets('offline answer is queued and the user is told', (tester) async {
    final meds = _twoDoses()..actFailure = const NetworkFailure();
    final store = MemoryPendingStore();
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), patients: _linked, meds: meds, store: store);

    await tester.tap(find.textContaining('Memantine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip this dose'));
    await tester.pumpAndSettle();

    expect(find.text('Done. It will be sent when you are online.'), findsOneWidget);
    expect(store.items.single.doseId, 2);
    expect(store.items.single.action, DoseAction.skipped);
  });

  testWidgets('snooze is refused after the limit and the screen stays', (tester) async {
    final meds = _twoDoses()..actFailure = const ConflictFailure();
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), patients: _linked, meds: meds);

    await tester.tap(find.textContaining('Memantine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remind me in 10 minutes'));
    await tester.pumpAndSettle();

    expect(find.text('You cannot postpone this dose again.'), findsOneWidget);
    expect(find.text('Time for your medicine'), findsOneWidget);
  });

  testWidgets('queued actions are sent when the patient opens the app', (tester) async {
    final meds = _twoDoses();
    final store = MemoryPendingStore()
      ..items = [
        // saved earlier while offline
        _pending(2),
      ];
    await _pump(tester, auth: FakeAuthRepository(savedUser: patientUser), patients: _linked, meds: meds, store: store);
    expect(meds.actions, [(2, DoseAction.taken)]);
    expect(store.items, isEmpty);
  });

  testWidgets('caregiver records a missed dose as taken', (tester) async {
    final meds = _twoDoses();
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), patients: _patientsOfCaregiver(), meds: meds);

    await tester.tap(find.text('Laila Samy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Doses today'));
    await tester.pumpAndSettle();
    expect(find.text('Mark as taken'), findsNWidgets(2));

    await tester.tap(find.text('Mark as taken').last);
    await tester.pumpAndSettle();
    expect(meds.actions, [(3, DoseAction.taken)]);
    expect(find.text('Mark as taken'), findsOneWidget);
  });

  testWidgets('caregiver acknowledges an alert', (tester) async {
    final alerts = FakeAlertsRepository([
      Alert(id: 9, type: AlertType.missedDose, acknowledged: false, message: 'Missed dose: Donepezil 5 mg at 08:00', createdAt: DateTime(2030, 1, 1, 8, 31)),
    ]);
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), patients: _patientsOfCaregiver(), alerts: alerts);

    await tester.tap(find.text('Laila Samy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(find.text('Missed dose: Donepezil 5 mg at 08:00'), findsOneWidget);

    await tester.tap(find.text('Acknowledge'));
    await tester.pumpAndSettle();
    expect(alerts.acknowledged, [9]);
    expect(find.text('Acknowledged'), findsOneWidget);
  });

  testWidgets('caregiver sees and deletes an appointment', (tester) async {
    final appointments = FakeAppointmentsRepository([
      Appointment(id: 4, title: 'Neurologist', dateTime: DateTime(2030, 5, 1, 10, 30), place: 'Dar El Fouad'),
    ]);
    await _pump(tester, auth: FakeAuthRepository(savedUser: caregiverUser), patients: _patientsOfCaregiver(), appointments: appointments);

    await tester.tap(find.text('Laila Samy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appointments'));
    await tester.pumpAndSettle();
    expect(find.text('Neurologist'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(appointments.items, isEmpty);
    expect(find.text('No upcoming appointments.'), findsOneWidget);
  });
}

PendingDoseAction _pending(int doseId) => PendingDoseAction(doseId: doseId, action: DoseAction.taken, at: DateTime(2030, 1, 1, 8, 2));

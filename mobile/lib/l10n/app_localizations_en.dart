// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Wens';

  @override
  String get login => 'Log in';

  @override
  String get register => 'Create account';

  @override
  String get logout => 'Log out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get phoneOptional => 'Phone (optional)';

  @override
  String get noAccount => 'I do not have an account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get caregiverRegisterTitle => 'Create a caregiver account';

  @override
  String get errorRequired => 'This field is required';

  @override
  String get errorEmailInvalid => 'Enter a valid email address';

  @override
  String get errorPasswordShort => 'Use at least 8 characters';

  @override
  String get errorNetwork =>
      'Cannot reach the server. Check your internet connection.';

  @override
  String get errorWrongCredentials => 'Wrong email or password';

  @override
  String get errorForbidden => 'You do not have access to this patient';

  @override
  String get errorValidation => 'Please check the data you entered';

  @override
  String get errorEmailTaken => 'This email is already registered';

  @override
  String get errorServer =>
      'Something went wrong on the server. Try again later.';

  @override
  String welcomeUser(String name) {
    return 'Hello, $name';
  }

  @override
  String get patientHomeTitle => 'My medicines';

  @override
  String get patientHomeEmpty => 'Your reminders will appear here.';

  @override
  String get caregiverHomeTitle => 'Care dashboard';

  @override
  String get caregiverHomeEmpty => 'Add your patient to start.';

  @override
  String get patientRegisterTitle => 'Create a patient account';

  @override
  String get imAPatient => 'I am a patient';

  @override
  String get errorConflict => 'This already exists or a limit was reached';

  @override
  String get tryAgain => 'Try again';

  @override
  String get addPatient => 'Add patient';

  @override
  String get patientName => 'Patient name';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get copy => 'Copy';

  @override
  String get call => 'Call';

  @override
  String get deviceLinked => 'Device linked';

  @override
  String get deviceNotLinked => 'Device not linked';

  @override
  String get inviteCodeTitle => 'Invitation code';

  @override
  String get generateCode => 'Generate code';

  @override
  String get generateNewCode => 'Generate a new code';

  @override
  String get inviteCodeHint => 'Valid for 24 hours. It works once.';

  @override
  String get medicalProfile => 'Medical profile';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get gender => 'Gender';

  @override
  String get bloodType => 'Blood type';

  @override
  String get diagnosis => 'Diagnosis';

  @override
  String get allergies => 'Allergies';

  @override
  String get doctorName => 'Doctor name';

  @override
  String get doctorPhone => 'Doctor phone';

  @override
  String get notes => 'Notes';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get emergencyContacts => 'Emergency contacts';

  @override
  String get addContact => 'Add contact';

  @override
  String get contactName => 'Name';

  @override
  String get contactPhone => 'Phone';

  @override
  String get relationship => 'Relationship (optional)';

  @override
  String get contactsLimit => 'You can add up to 5 contacts.';

  @override
  String get linkTitle => 'Link this device';

  @override
  String get linkInstructions =>
      'Ask your caregiver for the 6-digit code and enter it here.';

  @override
  String get codeLabel => 'Invitation code';

  @override
  String get linkButton => 'Link';

  @override
  String get errorBadCode => 'The code is wrong or has expired';

  @override
  String get errorCodeFormat => 'Enter the 6 digits';

  @override
  String get errorAlreadyLinked =>
      'This account is already linked to a patient';

  @override
  String get medicines => 'Medicines';

  @override
  String get addMedicine => 'Add medicine';

  @override
  String get editMedicine => 'Edit medicine';

  @override
  String get medicineName => 'Medicine name';

  @override
  String get dosage => 'Dose (for example 5 mg)';

  @override
  String get instructionsOptional => 'Instructions (optional)';

  @override
  String get addTime => 'Add time';

  @override
  String get everyDay => 'Every day';

  @override
  String get selectedDays => 'Selected days';

  @override
  String get timeRequired => 'Add at least one time';

  @override
  String get noMedicinesYet => 'No medicines yet. Tap Add medicine to start.';

  @override
  String get deleteMedicineHint =>
      'Coming doses are removed. Past doses stay in the history.';

  @override
  String get todayTitle => 'Today';

  @override
  String get noDosesToday => 'No medicines today.';

  @override
  String get nextDose => 'Next';

  @override
  String get doseStatusPending => 'Waiting';

  @override
  String get doseStatusTaken => 'Taken';

  @override
  String get doseStatusSkipped => 'Skipped';

  @override
  String get doseStatusMissed => 'Missed';

  @override
  String deleteMedicineQuestion(String name) {
    return 'Delete $name?';
  }

  @override
  String get reminderTitle => 'Time for your medicine';

  @override
  String get doseTaken => 'I took it';

  @override
  String get doseSnooze => 'Remind me in 10 minutes';

  @override
  String get doseSkip => 'Skip this dose';

  @override
  String get snoozeLimit => 'You cannot postpone this dose again.';

  @override
  String get actionSaved => 'Done. It will be sent when you are online.';

  @override
  String get actionSent => 'Done.';

  @override
  String get alreadyAnswered => 'This dose was already answered.';

  @override
  String get markTaken => 'Mark as taken';

  @override
  String get alerts => 'Alerts';

  @override
  String get noAlerts => 'No alerts.';

  @override
  String get acknowledge => 'Acknowledge';

  @override
  String get acknowledged => 'Acknowledged';

  @override
  String get appointments => 'Appointments';

  @override
  String get noAppointments => 'No upcoming appointments.';

  @override
  String get addAppointment => 'Add appointment';

  @override
  String get appointmentTitle => 'Title';

  @override
  String get appointmentPlace => 'Place';

  @override
  String get appointmentDateTime => 'Date and time';

  @override
  String get appointmentInPast => 'Choose a time in the future.';

  @override
  String get dosesToday => 'Doses today';

  @override
  String get location => 'Location';

  @override
  String get noLocationYet => 'The patient device has not sent a location yet.';

  @override
  String get lastSeen => 'Last seen';

  @override
  String get battery => 'Battery';

  @override
  String get openInMaps => 'Open in maps';

  @override
  String get locationConsentTitle => 'Share your location?';

  @override
  String get locationConsentBody =>
      'Your family can see where you are, so they can help if you get lost. You can say no.';

  @override
  String get notNow => 'Not now';

  @override
  String get agree => 'Agree';

  @override
  String get sosHold => 'Hold for 3 seconds to ask for help';

  @override
  String get sosKeepHolding => 'Keep holding...';

  @override
  String get sosSent => 'Help is on the way. Your family was alerted.';

  @override
  String get report => 'Report';

  @override
  String get sharePdf => 'Share as PDF';

  @override
  String get last7Days => '7 days';

  @override
  String get last30Days => '30 days';

  @override
  String get noReportData => 'No doses in this period.';

  @override
  String get openAlerts => 'Open alerts';
}

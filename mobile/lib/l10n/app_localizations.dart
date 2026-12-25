import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Wens'**
  String get appTitle;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone (optional)'**
  String get phoneOptional;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'I do not have an account'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @caregiverRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a caregiver account'**
  String get caregiverRegisterTitle;

  /// No description provided for @errorRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errorRequired;

  /// No description provided for @errorEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get errorEmailInvalid;

  /// No description provided for @errorPasswordShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters'**
  String get errorPasswordShort;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your internet connection.'**
  String get errorNetwork;

  /// No description provided for @errorWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get errorWrongCredentials;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have access to this patient'**
  String get errorForbidden;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the data you entered'**
  String get errorValidation;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered'**
  String get errorEmailTaken;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on the server. Try again later.'**
  String get errorServer;

  /// No description provided for @welcomeUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String welcomeUser(String name);

  /// No description provided for @patientHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'My medicines'**
  String get patientHomeTitle;

  /// No description provided for @patientHomeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your reminders will appear here.'**
  String get patientHomeEmpty;

  /// No description provided for @caregiverHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Care dashboard'**
  String get caregiverHomeTitle;

  /// No description provided for @caregiverHomeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your patient to start.'**
  String get caregiverHomeEmpty;

  /// No description provided for @patientRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a patient account'**
  String get patientRegisterTitle;

  /// No description provided for @imAPatient.
  ///
  /// In en, this message translates to:
  /// **'I am a patient'**
  String get imAPatient;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This already exists or a limit was reached'**
  String get errorConflict;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @addPatient.
  ///
  /// In en, this message translates to:
  /// **'Add patient'**
  String get addPatient;

  /// No description provided for @patientName.
  ///
  /// In en, this message translates to:
  /// **'Patient name'**
  String get patientName;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @deviceLinked.
  ///
  /// In en, this message translates to:
  /// **'Device linked'**
  String get deviceLinked;

  /// No description provided for @deviceNotLinked.
  ///
  /// In en, this message translates to:
  /// **'Device not linked'**
  String get deviceNotLinked;

  /// No description provided for @inviteCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get inviteCodeTitle;

  /// No description provided for @generateCode.
  ///
  /// In en, this message translates to:
  /// **'Generate code'**
  String get generateCode;

  /// No description provided for @generateNewCode.
  ///
  /// In en, this message translates to:
  /// **'Generate a new code'**
  String get generateNewCode;

  /// No description provided for @inviteCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Valid for 24 hours. It works once.'**
  String get inviteCodeHint;

  /// No description provided for @medicalProfile.
  ///
  /// In en, this message translates to:
  /// **'Medical profile'**
  String get medicalProfile;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dateOfBirth;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @bloodType.
  ///
  /// In en, this message translates to:
  /// **'Blood type'**
  String get bloodType;

  /// No description provided for @diagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get diagnosis;

  /// No description provided for @allergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get allergies;

  /// No description provided for @doctorName.
  ///
  /// In en, this message translates to:
  /// **'Doctor name'**
  String get doctorName;

  /// No description provided for @doctorPhone.
  ///
  /// In en, this message translates to:
  /// **'Doctor phone'**
  String get doctorPhone;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get profileSaved;

  /// No description provided for @emergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get emergencyContacts;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactPhone;

  /// No description provided for @relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship (optional)'**
  String get relationship;

  /// No description provided for @contactsLimit.
  ///
  /// In en, this message translates to:
  /// **'You can add up to 5 contacts.'**
  String get contactsLimit;

  /// No description provided for @linkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link this device'**
  String get linkTitle;

  /// No description provided for @linkInstructions.
  ///
  /// In en, this message translates to:
  /// **'Ask your caregiver for the 6-digit code and enter it here.'**
  String get linkInstructions;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get codeLabel;

  /// No description provided for @linkButton.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get linkButton;

  /// No description provided for @errorBadCode.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or has expired'**
  String get errorBadCode;

  /// No description provided for @errorCodeFormat.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6 digits'**
  String get errorCodeFormat;

  /// No description provided for @errorAlreadyLinked.
  ///
  /// In en, this message translates to:
  /// **'This account is already linked to a patient'**
  String get errorAlreadyLinked;

  /// No description provided for @medicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicines;

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get addMedicine;

  /// No description provided for @editMedicine.
  ///
  /// In en, this message translates to:
  /// **'Edit medicine'**
  String get editMedicine;

  /// No description provided for @medicineName.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get medicineName;

  /// No description provided for @dosage.
  ///
  /// In en, this message translates to:
  /// **'Dose (for example 5 mg)'**
  String get dosage;

  /// No description provided for @instructionsOptional.
  ///
  /// In en, this message translates to:
  /// **'Instructions (optional)'**
  String get instructionsOptional;

  /// No description provided for @addTime.
  ///
  /// In en, this message translates to:
  /// **'Add time'**
  String get addTime;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @selectedDays.
  ///
  /// In en, this message translates to:
  /// **'Selected days'**
  String get selectedDays;

  /// No description provided for @timeRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one time'**
  String get timeRequired;

  /// No description provided for @noMedicinesYet.
  ///
  /// In en, this message translates to:
  /// **'No medicines yet. Tap Add medicine to start.'**
  String get noMedicinesYet;

  /// No description provided for @deleteMedicineHint.
  ///
  /// In en, this message translates to:
  /// **'Coming doses are removed. Past doses stay in the history.'**
  String get deleteMedicineHint;

  /// No description provided for @todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayTitle;

  /// No description provided for @noDosesToday.
  ///
  /// In en, this message translates to:
  /// **'No medicines today.'**
  String get noDosesToday;

  /// No description provided for @nextDose.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextDose;

  /// No description provided for @doseStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get doseStatusPending;

  /// No description provided for @doseStatusTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get doseStatusTaken;

  /// No description provided for @doseStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get doseStatusSkipped;

  /// No description provided for @doseStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get doseStatusMissed;

  /// No description provided for @deleteMedicineQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteMedicineQuestion(String name);

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for your medicine'**
  String get reminderTitle;

  /// No description provided for @doseTaken.
  ///
  /// In en, this message translates to:
  /// **'I took it'**
  String get doseTaken;

  /// No description provided for @doseSnooze.
  ///
  /// In en, this message translates to:
  /// **'Remind me in 10 minutes'**
  String get doseSnooze;

  /// No description provided for @doseSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this dose'**
  String get doseSkip;

  /// No description provided for @snoozeLimit.
  ///
  /// In en, this message translates to:
  /// **'You cannot postpone this dose again.'**
  String get snoozeLimit;

  /// No description provided for @actionSaved.
  ///
  /// In en, this message translates to:
  /// **'Done. It will be sent when you are online.'**
  String get actionSaved;

  /// No description provided for @actionSent.
  ///
  /// In en, this message translates to:
  /// **'Done.'**
  String get actionSent;

  /// No description provided for @alreadyAnswered.
  ///
  /// In en, this message translates to:
  /// **'This dose was already answered.'**
  String get alreadyAnswered;

  /// No description provided for @markTaken.
  ///
  /// In en, this message translates to:
  /// **'Mark as taken'**
  String get markTaken;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @noAlerts.
  ///
  /// In en, this message translates to:
  /// **'No alerts.'**
  String get noAlerts;

  /// No description provided for @acknowledge.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get acknowledge;

  /// No description provided for @acknowledged.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged'**
  String get acknowledged;

  /// No description provided for @appointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointments;

  /// No description provided for @noAppointments.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments.'**
  String get noAppointments;

  /// No description provided for @addAppointment.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get addAppointment;

  /// No description provided for @appointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get appointmentTitle;

  /// No description provided for @appointmentPlace.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get appointmentPlace;

  /// No description provided for @appointmentDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get appointmentDateTime;

  /// No description provided for @appointmentInPast.
  ///
  /// In en, this message translates to:
  /// **'Choose a time in the future.'**
  String get appointmentInPast;

  /// No description provided for @dosesToday.
  ///
  /// In en, this message translates to:
  /// **'Doses today'**
  String get dosesToday;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @noLocationYet.
  ///
  /// In en, this message translates to:
  /// **'The patient device has not sent a location yet.'**
  String get noLocationYet;

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get lastSeen;

  /// No description provided for @battery.
  ///
  /// In en, this message translates to:
  /// **'Battery'**
  String get battery;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in maps'**
  String get openInMaps;

  /// No description provided for @locationConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your location?'**
  String get locationConsentTitle;

  /// No description provided for @locationConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Your family can see where you are, so they can help if you get lost. You can say no.'**
  String get locationConsentBody;

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @agree.
  ///
  /// In en, this message translates to:
  /// **'Agree'**
  String get agree;

  /// No description provided for @sosHold.
  ///
  /// In en, this message translates to:
  /// **'Hold for 3 seconds to ask for help'**
  String get sosHold;

  /// No description provided for @sosKeepHolding.
  ///
  /// In en, this message translates to:
  /// **'Keep holding...'**
  String get sosKeepHolding;

  /// No description provided for @sosSent.
  ///
  /// In en, this message translates to:
  /// **'Help is on the way. Your family was alerted.'**
  String get sosSent;

  /// No description provided for @report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get report;

  /// No description provided for @sharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share as PDF'**
  String get sharePdf;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get last7Days;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get last30Days;

  /// No description provided for @noReportData.
  ///
  /// In en, this message translates to:
  /// **'No doses in this period.'**
  String get noReportData;

  /// No description provided for @openAlerts.
  ///
  /// In en, this message translates to:
  /// **'Open alerts'**
  String get openAlerts;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

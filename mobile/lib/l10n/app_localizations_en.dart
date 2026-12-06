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
}

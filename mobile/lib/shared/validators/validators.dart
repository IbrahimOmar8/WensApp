import '../../l10n/app_localizations.dart';

/// Form validators. Each one returns an error text, or null when the value is fine.
class Validators {
  Validators._();

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(AppLocalizations l10n, String? value) =>
      (value == null || value.trim().isEmpty) ? l10n.errorRequired : null;

  static String? email(AppLocalizations l10n, String? value) {
    final empty = required(l10n, value);
    if (empty != null) return empty;
    return _email.hasMatch(value!.trim()) ? null : l10n.errorEmailInvalid;
  }

  static String? password(AppLocalizations l10n, String? value) {
    final empty = required(l10n, value);
    if (empty != null) return empty;
    return value!.length >= 8 ? null : l10n.errorPasswordShort;
  }
}

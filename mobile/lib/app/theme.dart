import 'package:material_ui/material_ui.dart';

/// Two themes for two kinds of users.
/// The patient theme has larger text and buttons because the patient has memory and sight problems.
class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF2E74B5);

  static ThemeData caregiver() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
      );

  /// Text of at least 18 sp and touch targets of at least 56 dp (NFR-03).
  static ThemeData patient() {
    final base = caregiver();
    return base.copyWith(
      textTheme: _scaled(base.textTheme, 1.3),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  static TextTheme _scaled(TextTheme t, double factor) {
    TextStyle? s(TextStyle? x) =>
        x?.fontSize == null ? x : x!.copyWith(fontSize: x.fontSize! * factor);
    return t.copyWith(
      displayLarge: s(t.displayLarge),
      displayMedium: s(t.displayMedium),
      displaySmall: s(t.displaySmall),
      headlineLarge: s(t.headlineLarge),
      headlineMedium: s(t.headlineMedium),
      headlineSmall: s(t.headlineSmall),
      titleLarge: s(t.titleLarge),
      titleMedium: s(t.titleMedium),
      titleSmall: s(t.titleSmall),
      bodyLarge: s(t.bodyLarge),
      bodyMedium: s(t.bodyMedium),
      bodySmall: s(t.bodySmall),
      labelLarge: s(t.labelLarge),
      labelMedium: s(t.labelMedium),
      labelSmall: s(t.labelSmall),
    );
  }
}

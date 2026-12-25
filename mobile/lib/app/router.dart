import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/auth/domain/entities/auth_user.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/alerts/presentation/screens/alerts_screen.dart';
import '../features/appointments/presentation/screens/appointments_screen.dart';
import '../features/caregiver/presentation/screens/caregiver_home_screen.dart';
import '../features/location/presentation/screens/location_screen.dart';
import '../features/medications/presentation/screens/caregiver_doses_screen.dart';
import '../features/reports/presentation/screens/report_screen.dart';
import '../features/reminders/presentation/screens/reminder_screen.dart';
import '../features/medications/presentation/screens/medications_screen.dart';
import '../features/patient/presentation/screens/patient_home_screen.dart';
import '../features/patients/presentation/screens/patient_detail_screen.dart';

class Routes {
  Routes._();

  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const registerPatient = '/register/patient';
  static const caregiverHome = '/caregiver';
  static const patientHome = '/patient';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Re-run the redirect whenever the logged-in user changes.
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final location = state.matchedLocation;

      if (auth.isLoading) return Routes.splash;

      final user = auth.value;
      const publicRoutes = {Routes.login, Routes.register, Routes.registerPatient};

      if (user == null) {
        return publicRoutes.contains(location) ? null : Routes.login;
      }
      final home = user.role == UserRole.patient ? Routes.patientHome : Routes.caregiverHome;
      // A logged-in user stays inside the area of their own role.
      return location == home || location.startsWith('$home/') ? null : home;
    },
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(path: Routes.registerPatient, builder: (_, _) => const RegisterScreen(role: UserRole.patient)),
      GoRoute(
        path: Routes.caregiverHome,
        builder: (_, _) => const CaregiverHomeScreen(),
        routes: [
          GoRoute(
            path: 'patients/:id',
            builder: (_, state) => PatientDetailScreen(patientId: int.parse(state.pathParameters['id']!)),
            routes: [
              GoRoute(
                path: 'medications',
                builder: (_, state) => MedicationsScreen(patientId: int.parse(state.pathParameters['id']!)),
              ),
              GoRoute(
                path: 'doses',
                builder: (_, state) => CaregiverDosesScreen(patientId: int.parse(state.pathParameters['id']!)),
              ),
              GoRoute(
                path: 'alerts',
                builder: (_, state) => AlertsScreen(patientId: int.parse(state.pathParameters['id']!)),
              ),
              GoRoute(
                path: 'location',
                builder: (_, state) => LocationScreen(patientId: int.parse(state.pathParameters['id']!)),
              ),
              GoRoute(
                path: 'report',
                builder: (_, state) => ReportScreen(patientId: int.parse(state.pathParameters['id']!)),
              ),
              GoRoute(
                path: 'appointments',
                builder: (_, state) => AppointmentsScreen(patientId: int.parse(state.pathParameters['id']!)),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.patientHome,
        builder: (_, _) => const PatientHomeScreen(),
        routes: [
          GoRoute(
            path: 'reminder/:doseId',
            builder: (_, state) => ReminderScreen(doseId: int.parse(state.pathParameters['doseId']!)),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

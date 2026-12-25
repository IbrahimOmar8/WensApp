import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/app.dart' show rootScaffoldMessengerKey;
import '../../../../app/router.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../alerts/presentation/providers/alerts_providers.dart';
import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../domain/push.dart';
import '../providers/push_providers.dart';

/// Connects the phone to push messages for as long as someone is logged in:
/// registers the token with the server, keeps it fresh, shows messages that arrive while the
/// app is open and opens the alerts of the patient when a notification is tapped.
class PushListener extends ConsumerStatefulWidget {
  const PushListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends ConsumerState<PushListener> {
  final List<StreamSubscription<Object?>> _subs = [];
  int? _userId;

  @override
  void initState() {
    super.initState();
    // Also run once for a session restored before this widget was built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onUser(ref.read(authControllerProvider).value));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  Future<void> _onUser(AuthUser? user) async {
    final push = ref.read(pushMessagingProvider);
    if (user == null) {
      await _forget();
      return;
    }
    if (_userId == user.id) return;
    _userId = user.id;
    if (!await push.start() || !mounted) return;

    final token = await push.token();
    if (token != null) await _register(token);

    for (final s in _subs) {
      await s.cancel();
    }
    _subs
      ..clear()
      ..add(push.onTokenRefresh.listen(_register))
      ..add(push.onForeground.listen(_showInApp))
      ..add(push.onTap.listen(_open));

    final launch = await push.launchMessage();
    if (launch != null) _open(launch);
  }

  Future<void> _register(String token) async {
    ref.read(pushTokenHolderProvider).value = token;
    await ref.read(devicesRepositoryProvider).register(token);
  }

  /// Stops listening after logout. The token itself is removed from the server by
  /// [AuthController.logout], while the session is still valid.
  Future<void> _forget() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    _userId = null;
  }

  void _open(PushMessage m) {
    final user = ref.read(authControllerProvider).value;
    final id = m.patientId;
    if (user?.role != UserRole.caregiver || id == null) return;
    ref.read(routerProvider).go('/caregiver/patients/$id/alerts');
  }

  void _showInApp(PushMessage m) {
    final id = m.patientId;
    if (id != null) ref.invalidate(alertsProvider(id));
    final messenger = rootScaffoldMessengerKey.currentState;
    if (messenger == null) return;
    final t = AppLocalizations.of(rootScaffoldMessengerKey.currentContext ?? context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: Duration(seconds: m.isSos ? 30 : 8),
        content: Text([m.title, m.body].whereType<String>().join('\n')),
        action: ref.read(authControllerProvider).value?.role == UserRole.caregiver && id != null
            ? SnackBarAction(label: t.openAlerts, onPressed: () => _open(m))
            : null,
      ));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authControllerProvider, (_, next) => _onUser(next.value));
    return widget.child;
  }
}

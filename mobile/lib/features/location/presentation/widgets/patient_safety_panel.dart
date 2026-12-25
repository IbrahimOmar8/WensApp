import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/failure_l10n.dart';
import '../providers/location_providers.dart';

/// On the patient device: asks once for permission to share the location, sends it every
/// [interval] while the app is open, and shows the SOS button (UC-13, UC-14).
class PatientSafetyPanel extends ConsumerStatefulWidget {
  const PatientSafetyPanel({
    super.key,
    required this.patientId,
    this.interval = const Duration(minutes: 5),
    this.holdTime = const Duration(seconds: 3),
  });

  final int patientId;
  final Duration interval;

  /// FR-26: the button must be held so it is not pressed by accident.
  final Duration holdTime;

  @override
  ConsumerState<PatientSafetyPanel> createState() => _PatientSafetyPanelState();
}

class _PatientSafetyPanelState extends ConsumerState<PatientSafetyPanel> {
  Timer? _timer;
  Timer? _hold;
  bool _holding = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startSharing());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _hold?.cancel();
    super.dispose();
  }

  Future<void> _startSharing() async {
    final store = ref.read(locationConsentStoreProvider);
    var agreed = await store.read();
    if (agreed == null) {
      if (!mounted) return;
      agreed = await _askConsent();
      await store.write(agreed);
    }
    if (!agreed || !mounted) return;
    await _sendNow();
    _timer = Timer.periodic(widget.interval, (_) => _sendNow());
  }

  Future<bool> _askConsent() async {
    final l10n = AppLocalizations.of(context);
    final r = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.locationConsentTitle),
        content: Text(l10n.locationConsentBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.notNow)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.agree)),
        ],
      ),
    );
    return r ?? false;
  }

  Future<void> _sendNow() async {
    final point = await ref.read(deviceLocationProvider).current();
    if (point == null) return;
    await ref.read(locationRepositoryProvider).send(widget.patientId, point);
  }

  void _holdStart() {
    setState(() => _holding = true);
    _hold = Timer(widget.holdTime, _sendSos);
  }

  void _holdEnd() {
    _hold?.cancel();
    if (mounted) setState(() => _holding = false);
  }

  Future<void> _sendSos() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _holding = false;
      _sending = true;
    });
    // An SOS must go out even without a position, so the GPS wait is short and optional.
    final point = await ref.read(deviceLocationProvider).current();
    final result = await ref.read(locationRepositoryProvider).sos(widget.patientId, point);
    if (!mounted) return;
    setState(() => _sending = false);
    messenger.showSnackBar(SnackBar(
      content: Text(result.when(ok: (_) => l10n.sosSent, err: (f) => f.message(l10n))),
      duration: const Duration(seconds: 6),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Listener(
      onPointerDown: (_) => _sending ? null : _holdStart(),
      onPointerUp: (_) => _holdEnd(),
      onPointerCancel: (_) => _holdEnd(),
      child: Semantics(
        button: true,
        label: l10n.sosHold,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 72,
          decoration: BoxDecoration(
            color: _holding ? scheme.error.withValues(alpha: 0.75) : scheme.error,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: _sending
              ? const SizedBox(height: 28, width: 28, child: CircularProgressIndicator(color: Colors.white))
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.sos, color: Colors.white, size: 36),
                  const SizedBox(width: 12),
                  Text(_holding ? l10n.sosKeepHolding : l10n.sosHold,
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                ]),
        ),
      ),
    );
  }
}

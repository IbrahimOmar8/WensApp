import '../../medications/domain/entities/medication.dart';

/// A dose action that could not be sent because the phone was offline (NFR-02).
class PendingDoseAction {
  const PendingDoseAction({required this.doseId, required this.action, required this.at});

  final int doseId;
  final DoseAction action;

  /// When the user pressed the button on the phone.
  final DateTime at;

  Map<String, dynamic> toJson() => {'doseId': doseId, 'action': action.name, 'at': at.toIso8601String()};

  factory PendingDoseAction.fromJson(Map<String, dynamic> j) => PendingDoseAction(
        doseId: (j['doseId'] as num).toInt(),
        action: DoseAction.values.byName(j['action'] as String),
        at: DateTime.parse(j['at'] as String),
      );
}

abstract interface class PendingActionsStore {
  Future<List<PendingDoseAction>> load();

  Future<void> save(List<PendingDoseAction> actions);
}

enum AlertType { missedDose, sos }

/// An alert in the caregiver inbox (FR-20, FR-21).
class Alert {
  const Alert({
    required this.id,
    required this.type,
    required this.acknowledged,
    required this.message,
    required this.createdAt,
  });

  final int id;
  final AlertType type;
  final bool acknowledged;
  final String message;
  final DateTime createdAt;
}

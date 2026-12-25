import '../../../../core/error/result.dart';
import '../entities/alert.dart';

abstract interface class AlertsRepository {
  /// Newest first.
  Future<Result<List<Alert>>> list(int patientId);

  Future<Result<Alert>> acknowledge(int alertId);
}

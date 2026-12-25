import '../../../core/error/result.dart';

/// A push message, reduced to what the app uses.
class PushMessage {
  const PushMessage({required this.type, this.patientId, this.title, this.body});

  /// SOS, MISSED_DOSE or APPOINTMENT (the `type` field the backend puts in the data).
  final String type;
  final int? patientId;
  final String? title;
  final String? body;

  factory PushMessage.fromData(Map<String, dynamic> data, {String? title, String? body}) => PushMessage(
        type: (data['type'] as String?) ?? '',
        patientId: int.tryParse('${data['patientId'] ?? ''}'),
        title: title,
        body: body,
      );

  bool get isSos => type == 'SOS';
}

/// The phone side of push messages. The Firebase implementation is in data/.
abstract class PushMessaging {
  /// Starts Firebase. Returns false when the app has no Firebase configuration
  /// (google-services.json missing), in which case everything else is a no-op.
  Future<bool> start();

  /// Asks for the notification permission (Android 13+) and returns the token, or null.
  Future<String?> token();

  Stream<String> get onTokenRefresh;

  /// A message that arrived while the app is open.
  Stream<PushMessage> get onForeground;

  /// The user tapped a notification while the app was in the background.
  Stream<PushMessage> get onTap;

  /// The notification that opened the app from the terminated state, if any.
  Future<PushMessage?> launchMessage();
}

abstract class DevicesRepository {
  Future<Result<void>> register(String fcmToken);
  Future<Result<void>> unregister(String fcmToken);
}

/// Used when Firebase is not configured and in tests.
class NoopPushMessaging implements PushMessaging {
  @override
  Future<bool> start() async => false;
  @override
  Future<String?> token() async => null;
  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  Stream<PushMessage> get onForeground => const Stream.empty();
  @override
  Stream<PushMessage> get onTap => const Stream.empty();
  @override
  Future<PushMessage?> launchMessage() async => null;
}

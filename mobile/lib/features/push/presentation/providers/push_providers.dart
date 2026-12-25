import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../data/devices_repository_impl.dart';
import '../../data/firebase_push_messaging.dart';
import '../../domain/push.dart';

final pushMessagingProvider = Provider<PushMessaging>((ref) => FirebasePushMessaging());

final devicesRepositoryProvider = Provider<DevicesRepository>((ref) => DevicesRepositoryImpl(ref.watch(dioProvider)));

/// The token of this phone, kept so that logout can remove it from the server.
class PushTokenHolder {
  String? value;
}

final pushTokenHolderProvider = Provider<PushTokenHolder>((ref) => PushTokenHolder());

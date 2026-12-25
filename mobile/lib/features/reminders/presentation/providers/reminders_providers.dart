import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../medications/presentation/providers/medications_providers.dart';
import '../../data/local_notifications_scheduler.dart';
import '../../data/shared_prefs_pending_actions_store.dart';
import '../../domain/dose_action_service.dart';
import '../../domain/pending_dose_action.dart';
import '../../domain/reminder_scheduler.dart';

final pendingActionsStoreProvider = Provider<PendingActionsStore>((ref) => SharedPrefsPendingActionsStore());

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) => LocalNotificationsScheduler());

final doseActionServiceProvider = Provider<DoseActionService>((ref) => DoseActionService(
      ref.watch(medicationsRepositoryProvider),
      ref.watch(pendingActionsStoreProvider),
      ref.watch(reminderSchedulerProvider),
    ));

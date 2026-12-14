import 'dart:async';
import 'package:flutter/material.dart';
import 'package:islami_hayat/core/storage/secure_private_user_store.dart';
import 'package:islami_hayat/features/notifications/data/android_local_notification_scheduler_t0291.dart';
import 'package:islami_hayat/features/notifications/data/secure_notification_preferences_store.dart';
import 'package:islami_hayat/features/notifications/domain/daily_verse_notification_t0291.dart';
import 'package:islami_hayat/features/notifications/domain/dhikr_reminder_t0293.dart';
import 'package:islami_hayat/features/notifications/domain/notification_preferences.dart';
import 'package:islami_hayat/features/notifications/presentation/notification_settings_page.dart';
import 'package:islami_hayat/features/today/data/daily_verse_repository.dart';

Future<void> openNotificationSettings(
  BuildContext context, {
  NotificationPreferencesStore? notificationPreferencesStore,
  Future<bool> Function(NotificationCategory category)? permissionRequester,
  Future<void> Function(
    NotificationPreferences preferences,
    String languageCode,
  )?
  scheduleSync,
}) async {
  final languageCode = Localizations.localeOf(context).languageCode;
  final store =
      notificationPreferencesStore ??
      SecureNotificationPreferencesStore(SecurePrivateUserStore());
  final injectedRequester = permissionRequester;
  final scheduler = injectedRequester == null
      ? NotificationRuntimeT0291.instance.scheduler
      : null;

  Future<void> syncSchedule(NotificationPreferences preferences) async {
    final injectedSync = scheduleSync;
    if (injectedSync != null) {
      await injectedSync(preferences, languageCode);
      return;
    }
    if (injectedRequester != null) return;

    final dailyVerseCoordinator = DailyVerseNotificationCoordinatorT0291(
      dailyVerseDataSource: DailyVerseRepository(),
      preferencesStore: store,
      scheduler: scheduler!,
    );
    await DailyVerseNotificationOrchestratorT0291(
      coordinator: dailyVerseCoordinator,
    ).sync(languageCode: languageCode, preferences: preferences);

    final dhikrCoordinator = DhikrReminderCoordinatorT0293(
      preferencesStore: store,
      scheduler: scheduler,
    );
    await DhikrReminderOrchestratorT0293(
      coordinator: dhikrCoordinator,
    ).sync(languageCode: languageCode, preferences: preferences);
  }

  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => NotificationSettingsPage(
        store: store,
        onEnableRequested:
            injectedRequester ?? (_) => scheduler!.requestUserPermission(),
        onChanged: (preferences) {
          unawaited(syncSchedule(preferences).catchError((Object _) {}));
        },
      ),
    ),
  );
}

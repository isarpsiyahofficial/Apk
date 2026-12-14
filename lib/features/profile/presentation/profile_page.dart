import 'dart:async';

import 'package:flutter/material.dart';
import 'package:islami_hayat/features/notifications/domain/notification_preferences.dart';
import 'package:islami_hayat/features/notifications/presentation/open_notification_settings.dart';
import 'package:islami_hayat/features/premium/presentation/premium_value_page.dart';
import 'package:islami_hayat/features/profile/presentation/privacy_controls_page_t0303_t0304.dart';
import 'package:islami_hayat/features/profile/presentation/sources_licenses_page.dart';
import 'package:islami_hayat/l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    this.notificationPreferencesStore,
    this.notificationPermissionRequester,
    this.notificationScheduleSync,
  });

  final NotificationPreferencesStore? notificationPreferencesStore;
  final Future<bool> Function(NotificationCategory category)?
  notificationPermissionRequester;
  final Future<void> Function(
    NotificationPreferences preferences,
    String languageCode,
  )?
  notificationScheduleSync;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      children: [
        Text(l10n.profileTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(l10n.profileSubtitle, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 28),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            minVerticalPadding: 16,
            leading: const Icon(Icons.notifications_none_outlined),
            title: Text(l10n.notificationTitle),
            subtitle: Text(l10n.notificationProfileSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              unawaited(
                openNotificationSettings(
                  context,
                  notificationPreferencesStore: notificationPreferencesStore,
                  permissionRequester: notificationPermissionRequester,
                  scheduleSync: notificationScheduleSync,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            minVerticalPadding: 16,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.privacyTitle),
            subtitle: Text(l10n.privacySubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PrivacyControlsPageT0303T0304(),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            minVerticalPadding: 16,
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(l10n.premiumProfileTitle),
            subtitle: Text(l10n.premiumProfileSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PremiumValuePage(),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Card(
          margin: EdgeInsets.zero,
          child: ListTile(
            minVerticalPadding: 16,
            leading: const Icon(Icons.fact_check_outlined),
            title: Text(l10n.sourcesLicensesTitle),
            subtitle: Text(l10n.sourcesLicensesSubtitle),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SourcesLicensesPage(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

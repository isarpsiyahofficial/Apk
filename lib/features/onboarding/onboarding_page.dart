import 'package:flutter/material.dart';
import 'package:islami_hayat/features/notifications/presentation/open_notification_settings.dart';
import 'package:islami_hayat/l10n/app_localizations.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.onLanguageSelected,
    required this.onComplete,
    required this.onContinueWithoutSaving,
    this.onOpenNotificationSettings,
  });

  final ValueChanged<String> onLanguageSelected;
  final Future<bool> Function() onComplete;
  final Future<bool> Function() onContinueWithoutSaving;
  final Future<void> Function(BuildContext)? onOpenNotificationSettings;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  var _step = 0;
  var _busy = false;
  var _saveError = false;

  Future<void> _complete() async {
    setState(() => _busy = true);
    final saved = await widget.onComplete();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _saveError = !saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: _step == 0
          ? null
          : AppBar(
              leading: BackButton(
                onPressed: () {
                  if (!_busy) {
                    setState(() {
                      _step--;
                      _saveError = false;
                    });
                  }
                },
              ),
              automaticallyImplyLeading: false,
            ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Text(l10n.appName, style: theme.textTheme.labelLarge),
                const SizedBox(height: 12),
                Text(
                  switch (_step) {
                    0 => l10n.onboardingLanguageTitle,
                    1 => l10n.onboardingIntroTitle,
                    _ => l10n.notificationTitle,
                  },
                  style: theme.textTheme.headlineMedium,
                  key: const ValueKey('onboarding-title'),
                ),
                const SizedBox(height: 16),
                if (_step == 0) ...[
                  _language('tr', l10n.onboardingLanguageTr),
                  _language('en', l10n.onboardingLanguageEn),
                  _language('ar', l10n.onboardingLanguageAr),
                ] else if (_step == 1) ...[
                  Text(l10n.onboardingIntroBody),
                  const SizedBox(height: 12),
                  for (final entry in [
                    (Icons.menu_book_outlined, l10n.navQuran),
                    (Icons.favorite_border, l10n.duaLibraryTitle),
                    (Icons.touch_app_outlined, l10n.navDhikr),
                    (Icons.history_edu_outlined, l10n.onboardingHistory),
                  ])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(entry.$1),
                      title: Text(entry.$2),
                    ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(() => _step = 2),
                    child: Text(l10n.onboardingNext),
                  ),
                ] else ...[
                  Text(l10n.notificationIntro),
                  const SizedBox(height: 12),
                  for (final label in [
                    l10n.notificationDailyVerse,
                    l10n.notificationDailyDua,
                    l10n.notificationDhikrReminder,
                    l10n.notificationReligiousDay,
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(label, style: theme.textTheme.titleSmall),
                    ),
                  const SizedBox(height: 12),
                  Text(l10n.onboardingNotificationsAvailability),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _busy
                        ? null
                        : () async {
                            final open =
                                widget.onOpenNotificationSettings ??
                                openNotificationSettings;
                            await open(context);
                          },
                    child: Text(l10n.onboardingNotificationSettings),
                  ),
                  FilledButton(
                    onPressed: _busy ? null : _complete,
                    child: Text(l10n.onboardingFinish),
                  ),
                  if (_saveError) ...[
                    Text(
                      l10n.onboardingSaveError,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                    TextButton(
                      onPressed: _busy ? null : widget.onContinueWithoutSaving,
                      child: Text(l10n.onboardingContinueWithoutSaving),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _language(String code, String localizedName) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: OutlinedButton(
      key: ValueKey('onboarding-language-$code'),
      onPressed: () {
        widget.onLanguageSelected(code);
        setState(() => _step = 1);
      },
      child: Text(localizedName),
    ),
  );
}

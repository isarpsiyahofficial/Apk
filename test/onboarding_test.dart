import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islami_hayat/app.dart';
import 'package:islami_hayat/core/storage/storage_boundaries.dart';
import 'package:islami_hayat/features/notifications/presentation/notification_settings_page.dart';
import 'package:islami_hayat/features/onboarding/onboarding_page.dart';
import 'package:islami_hayat/features/onboarding/onboarding_preferences.dart';
import 'package:islami_hayat/l10n/app_localizations.dart';
import 'package:islami_hayat/shell/app_shell.dart';

class _Store implements PrivateUserStore {
  final values = <String, String>{};
  bool fail = false;

  @override
  StorageDomain get domain => StorageDomain.privateUserData;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    if (fail) throw StateError('storage unavailable');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async => values.remove(key);
  @override
  Future<void> clear() async => values.clear();
}

AppLocalizations _l10n(WidgetTester tester) => AppLocalizations.of(
  tester.element(find.byKey(const ValueKey('onboarding-title'))),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final code in OnboardingPreferences.supportedLanguages) {
    testWidgets('$code loads and stays selected on next launch', (
      tester,
    ) async {
      final store = _Store();
      final prefs = OnboardingPreferences(store);
      final completed = <String>[];
      await tester.pumpWidget(
        IslamiHayatApp(
          onboardingPreferences: prefs,
          onOnboardingComplete: completed.add,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppShell), findsNothing);
      await _tap(tester, find.byKey(ValueKey('onboarding-language-$code')));
      final l10n = _l10n(tester);
      expect(l10n.localeName, code);
      expect(
        Directionality.of(tester.element(find.text(l10n.onboardingIntroTitle))),
        code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(store.values, isEmpty);
      await _tap(tester, find.text(l10n.onboardingNext));
      expect(
        find.text(l10n.onboardingNotificationsAvailability),
        findsOneWidget,
      );
      expect(find.byType(NotificationSettingsPage), findsNothing);
      await _tap(tester, find.text(l10n.onboardingFinish));
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(OnboardingPage), findsNothing);
      expect(await prefs.restoreLanguage(), code);
      expect(completed, [code]);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        IslamiHayatApp(
          onboardingPreferences: prefs,
          locale: Locale((await prefs.restoreLanguage())!),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OnboardingPage), findsNothing);
      expect(find.byType(AppShell), findsOneWidget);
      expect(
        Localizations.localeOf(
          tester.element(find.byType(AppShell)),
        ).languageCode,
        code,
      );
    });
  }

  testWidgets(
    'settings open only after an explicit tap; denial can be skipped',
    (tester) async {
      final prefs = OnboardingPreferences(_Store());
      var permissionRequests = 0;
      await tester.pumpWidget(
        IslamiHayatApp(
          onboardingPreferences: prefs,
          onOpenNotificationSettings: (context) =>
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => NotificationSettingsPage(
                    onEnableRequested: (_) async {
                      permissionRequests++;
                      return false;
                    },
                  ),
                ),
              ),
        ),
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.byKey(const ValueKey('onboarding-language-en')));
      final l10n = _l10n(tester);
      await _tap(tester, find.text(l10n.onboardingNext));
      expect(permissionRequests, 0);
      await _tap(tester, find.text(l10n.onboardingNotificationSettings));
      expect(permissionRequests, 0);
      await _tap(tester, find.byType(Switch).first);
      expect(permissionRequests, 1);
      expect(find.text(l10n.notificationPermissionError), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await _tap(tester, find.text(l10n.onboardingFinish));
      expect(find.byType(AppShell), findsOneWidget);
    },
  );

  testWidgets('storage failure does not lock the user out', (tester) async {
    final prefs = OnboardingPreferences(_Store()..fail = true);
    await tester.pumpWidget(IslamiHayatApp(onboardingPreferences: prefs));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('onboarding-language-tr')));
    final l10n = _l10n(tester);
    await _tap(tester, find.text(l10n.onboardingNext));
    await _tap(tester, find.text(l10n.onboardingFinish));
    expect(find.text(l10n.onboardingSaveError), findsOneWidget);
    final continueWithoutSaving = find.text(
      l10n.onboardingContinueWithoutSaving,
    );
    await tester.scrollUntilVisible(continueWithoutSaving, 140);
    await _tap(tester, continueWithoutSaving);
    expect(find.byType(AppShell), findsOneWidget);
    expect(await prefs.restoreLanguage(), isNull);
  });

  test('invalid persisted locale is not accepted', () async {
    final store = _Store()..values[OnboardingPreferences.languageKey] = 'zz';
    final prefs = OnboardingPreferences(store);
    expect(await prefs.restoreLanguage(), isNull);
    await expectLater(prefs.complete('zz'), throwsArgumentError);
  });
}

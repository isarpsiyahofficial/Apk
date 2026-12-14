import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islami_hayat/core/storage/storage_boundaries.dart';
import 'package:islami_hayat/features/quran/data/quran_reading_progress_repository.dart';
import 'package:islami_hayat/features/quran/data/quran_search_repository.dart';
import 'package:islami_hayat/features/today/data/daily_verse_repository.dart';
import 'package:islami_hayat/l10n/app_localizations.dart';
import 'package:islami_hayat/shell/app_shell.dart';

void main() {
  for (final (id, tab) in [('dhikr', 3), ('explore', 2)]) {
    testWidgets('Today shortcut opens the existing $id tab', (tester) async {
      await _pumpShell(tester);
      await _tapShortcut(tester, id);
      expect(_selectedIndex(tester), tab);
    });
  }

  testWidgets('Today shortcut respects the offline navigation guard', (
    tester,
  ) async {
    var checks = 0;
    await _pumpShell(
      tester,
      guard: () async {
        checks++;
        return false;
      },
    );
    await _tapShortcut(tester, 'dhikr');
    expect(checks, 1);
    expect(_selectedIndex(tester), 0);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('Konu Ara opens local search and hides unapproved references', (
    tester,
  ) async {
    await _pumpShell(tester);
    await _tapShortcut(tester, 'topic-search');
    final query = find.byKey(const Key('topic-search-query'));
    expect(query, findsOneWidget);
    await tester.enterText(query, 'Sabır');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('topic-search-pending')), findsOneWidget);
    expect(tester.widget<TextField>(query).controller?.text, isEmpty);
    expect(find.byKey(const Key('topic-verse-2:153')), findsNothing);
  });

  testWidgets('unwired destinations are not presented as working buttons', (
    tester,
  ) async {
    await _pumpShell(tester);
    for (final id in ['dua']) {
      final shortcut = find.byKey(ValueKey('today-quick-$id'));
      expect(tester.widget<InkWell>(shortcut).onTap, isNull);
    }
  });
}

Future<void> _pumpShell(
  WidgetTester tester, {
  Future<bool> Function()? guard,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AppShell(
        canEnterNewContent: guard,
        quranProgressRepository: QuranReadingProgressRepository(_MemoryStore()),
        dailyVerseRepository: _DailyVerseFixture(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapShortcut(WidgetTester tester, String id) async {
  final shortcut = find.byKey(ValueKey('today-quick-$id'));
  await tester.ensureVisible(shortcut);
  await tester.tap(shortcut);
  await tester.pumpAndSettle();
}

int _selectedIndex(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

final class _DailyVerseFixture implements DailyVerseDataSource {
  @override
  Future<DailyVerse> forDate({
    required DateTime date,
    required String languageCode,
  }) async => const DailyVerse(
    address: QuranAddress(surah: 2, ayah: 286),
    arabic: 'test fixture',
    translation: 'test fixture',
    surahDisplayName: 'test fixture',
  );
}

final class _MemoryStore implements PrivateUserStore {
  final _values = <String, String>{};

  @override
  StorageDomain get domain => StorageDomain.privateUserData;

  @override
  Future<void> clear() async => _values.clear();

  @override
  Future<void> delete(String key) async => _values.remove(key);

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;
}

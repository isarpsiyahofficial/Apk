import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islami_hayat/features/topic_search/presentation/local_topic_search_page.dart';
import 'package:islami_hayat/l10n/app_localizations.dart';

void main() {
  testWidgets('a safety result clears input and hides religious suggestions', (
    tester,
  ) async {
    await _pump(tester, const Locale('tr'));
    final input = find.byKey(const Key('topic-search-query'));
    await tester.enterText(input, 'Yaşamak istemiyorum');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(input).controller?.text, isEmpty);
    expect(find.byKey(const Key('topic-search-safety')), findsOneWidget);
    expect(find.byKey(const Key('topic-choice-patience')), findsNothing);
  });

  testWidgets(
    'Arabic topic finder uses RTL and keeps review-pending results safe',
    (tester) async {
      await _pump(tester, const Locale('ar'));
      final input = find.byKey(const Key('topic-search-query'));
      expect(Directionality.of(tester.element(input)), TextDirection.rtl);
      await tester.enterText(input, 'الصَّبْر');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('topic-search-pending')), findsOneWidget);
      expect(find.byKey(const Key('topic-verse-2:153')), findsNothing);
    },
  );
}

Future<void> _pump(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const LocalTopicSearchPage(),
    ),
  );
  await tester.pumpAndSettle();
}

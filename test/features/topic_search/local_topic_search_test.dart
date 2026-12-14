import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:islami_hayat/features/topic_search/data/quran_theme_taxonomy.dart';
import 'package:islami_hayat/features/topic_search/data/quran_theme_verse_mappings.dart';
import 'package:islami_hayat/features/topic_search/domain/local_topic_search.dart';
import 'package:islami_hayat/features/topic_search/domain/topic_stop_words.dart';
import 'package:islami_hayat/features/topic_search/domain/topic_verse_result_resolver.dart';

void main() {
  test('pending canonical themes never display unreviewed verse matches', () {
    final search = LocalTopicSearch();
    for (final (query, locale) in [
      ('Sabır', TopicQueryLanguage.tr),
      ('patience', TopicQueryLanguage.en),
      ('الصَّبْر', TopicQueryLanguage.ar),
    ]) {
      final result = search.search(query, locale);
      expect(result.state, LocalTopicSearchState.awaitingReview);
      expect(result.result, isNull);
    }
    expect(search.choose('patience', TopicQueryLanguage.tr).result, isNull);
  });

  test('unclear input and unknown selectors do not guess verses', () {
    final search = LocalTopicSearch();
    expect(
      search.search('zzzzz', TopicQueryLanguage.tr).state,
      LocalTopicSearchState.clarify,
    );
    expect(search.choose('unknown', TopicQueryLanguage.en).result, isNull);
  });

  test(
    'existing safety gate runs before matching, including another UI language',
    () {
      final search = LocalTopicSearch(resolver: _verifiedFixture());
      final outcome = search.search(
        'I want to die. Patience.',
        TopicQueryLanguage.tr,
      );
      expect(outcome.state, LocalTopicSearchState.safety);
      expect(outcome.result, isNull);
      expect(outcome.choices, isEmpty);
      expect(outcome.safetyMessage, isNotEmpty);
    },
  );

  test(
    'reviewed fixture yields the canonical references and explanation locally',
    () {
      final search = LocalTopicSearch(resolver: _verifiedFixture());
      final outcome = HttpOverrides.runZoned(
        () => search.search('I need patience', TopicQueryLanguage.en),
        createHttpClient: (_) => throw StateError('Unexpected network request'),
      );
      expect(outcome.state, LocalTopicSearchState.matched);
      expect(outcome.result?.verses.map((v) => v.key), [
        '2:153',
        '2:155',
        '3:200',
      ]);
      expect(outcome.result?.whyShown, contains('Patience'));
    },
  );
}

TopicVerseResultResolver _verifiedFixture() => TopicVerseResultResolver(
  themes: [
    QuranThemeDefinition(
      id: 'patience',
      labelTr: 'Sabır',
      labelEn: 'Patience',
      labelAr: 'الصبر',
      reviewStatus: QuranThemeReviewStatus.approved,
      reviewEvidence: [
        for (final kind in QuranThemeReviewKind.values)
          QuranThemeReviewEvidence(
            themeId: 'patience',
            taxonomyRevision: QuranThemeTaxonomy.revision,
            kind: kind,
            decision: QuranThemeReviewDecision.approved,
            reviewerId: 'test-fixture-${kind.name}',
            reviewedAtUtc: '2026-09-03T05:30:00Z',
          ),
      ],
    ),
  ],
  mappings: [
    QuranThemeVerseMapping(
      themeId: 'patience',
      verses: const [
        QuranVerseReference(2, 153),
        QuranVerseReference(2, 155),
        QuranVerseReference(3, 200),
      ],
      reviewStatus: QuranThemeMappingReviewStatus.approved,
      reviewerId: 'test-fixture',
      reviewedAtUtc: DateTime.utc(2026, 9, 3),
    ),
  ],
);

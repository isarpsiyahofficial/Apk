import 'package:islami_hayat/features/topic_search/data/quran_theme_taxonomy.dart';
import 'package:islami_hayat/features/topic_search/domain/topic_crisis_safety_gate.dart';
import 'package:islami_hayat/features/topic_search/domain/topic_stop_words.dart';
import 'package:islami_hayat/features/topic_search/domain/topic_theme_confidence_gate.dart';
import 'package:islami_hayat/features/topic_search/domain/topic_theme_scorer.dart';
import 'package:islami_hayat/features/topic_search/domain/topic_verse_result_resolver.dart';

enum LocalTopicSearchState { clarify, awaitingReview, matched, safety }

final class LocalTopicSearchOutcome {
  const LocalTopicSearchOutcome._(
    this.state, {
    this.choices = const [],
    this.result,
    this.safetyMessage,
  });

  final LocalTopicSearchState state;
  final List<String> choices;
  final TopicVerseResult? result;
  final String? safetyMessage;
}

/// Pure local composition: no storage, analytics, logging or network access.
final class LocalTopicSearch {
  LocalTopicSearch({TopicVerseResultResolver? resolver})
    : _resolver = resolver ?? TopicVerseResultResolver.productionCatalog();

  final TopicVerseResultResolver _resolver;

  static String label(
    QuranThemeDefinition theme,
    TopicQueryLanguage language,
  ) => switch (language) {
    TopicQueryLanguage.tr => theme.labelTr,
    TopicQueryLanguage.en => theme.labelEn,
    TopicQueryLanguage.ar => theme.labelAr,
  };

  LocalTopicSearchOutcome search(String rawQuery, TopicQueryLanguage language) {
    final preferred = TopicCrisisLocale.values.byName(language.name);
    // A user may type in another supported language while the UI stays fixed.
    for (final locale in [
      preferred,
      ...TopicCrisisLocale.values.where((locale) => locale != preferred),
    ]) {
      final crisis = TopicCrisisSafetyGate.evaluate(rawQuery, locale: locale);
      if (!crisis.mayContinueToReligiousMatching) {
        return LocalTopicSearchOutcome._(
          LocalTopicSearchState.safety,
          safetyMessage: crisis.supportMessage,
        );
      }
    }
    final tokens = TopicStopWords.contentTokensFromRawQuery(rawQuery, language);
    final signals = [
      for (final theme in QuranThemeTaxonomy.themes)
        _signalFor(theme, language),
    ];
    return _resolve(
      TopicThemeConfidenceGate.decide(
        TopicThemeScorer.score(queryTokens: tokens, themes: signals),
      ),
      language,
    );
  }

  LocalTopicSearchOutcome choose(String themeId, TopicQueryLanguage language) {
    if (QuranThemeTaxonomy.byId(themeId) == null) {
      return const LocalTopicSearchOutcome._(LocalTopicSearchState.clarify);
    }
    return _resolve(TopicThemeDecision.matchedThemes([themeId]), language);
  }

  LocalTopicSearchOutcome _resolve(
    TopicThemeDecision decision,
    TopicQueryLanguage language,
  ) {
    if (!decision.mayResolveVerses) {
      return LocalTopicSearchOutcome._(
        LocalTopicSearchState.clarify,
        choices: decision.clarificationCandidateIds,
      );
    }
    final result = _resolver.resolve(
      decision,
      locale: TopicResultLocale.values.byName(language.name),
    );
    return result == null
        ? const LocalTopicSearchOutcome._(LocalTopicSearchState.awaitingReview)
        : LocalTopicSearchOutcome._(
            LocalTopicSearchState.matched,
            result: result,
          );
  }

  static TopicThemeSignalSet _signalFor(
    QuranThemeDefinition theme,
    TopicQueryLanguage language,
  ) {
    // Match only labels from the canonical taxonomy; no textual inference or
    // unchecked alternate Quran references are added here.
    final tokens = TopicStopWords.contentTokensFromRawQuery(
      label(theme, language),
      language,
    );
    return TopicThemeSignalSet(
      themeId: theme.id,
      tokenSignals: tokens,
      phraseSignals: tokens.length > 1 ? [tokens] : const [],
    );
  }
}

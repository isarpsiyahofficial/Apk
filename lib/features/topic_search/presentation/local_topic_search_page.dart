import 'package:flutter/material.dart';
import 'package:islami_hayat/features/quran/data/quran_search_repository.dart';
import 'package:islami_hayat/features/topic_search/data/quran_theme_taxonomy.dart';
import 'package:islami_hayat/features/topic_search/domain/local_topic_search.dart';
import 'package:islami_hayat/features/topic_search/domain/topic_stop_words.dart';
import 'package:islami_hayat/l10n/app_localizations.dart';

final class LocalTopicSearchPage extends StatefulWidget {
  const LocalTopicSearchPage({super.key, this.search});

  final LocalTopicSearch? search;

  @override
  State<LocalTopicSearchPage> createState() => _LocalTopicSearchPageState();
}

class _LocalTopicSearchPageState extends State<LocalTopicSearchPage> {
  final _controller = TextEditingController();
  late final _search = widget.search ?? LocalTopicSearch();
  LocalTopicSearchOutcome? _outcome;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(TopicQueryLanguage language) {
    if (_controller.text.trim().isEmpty) return;
    final outcome = _search.search(_controller.text, language);
    _controller.clear();
    FocusScope.of(context).unfocus();
    setState(() => _outcome = outcome);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = switch (Localizations.localeOf(context).languageCode) {
      'en' => TopicQueryLanguage.en,
      'ar' => TopicQueryLanguage.ar,
      _ => TopicQueryLanguage.tr,
    };
    final outcome = _outcome;
    final safety = outcome?.state == LocalTopicSearchState.safety;
    final choices = outcome?.choices ?? const <String>[];
    final result = outcome?.result;
    final themes = choices.isEmpty
        ? QuranThemeTaxonomy.themes
        : QuranThemeTaxonomy.themes.where(
            (theme) => choices.contains(theme.id),
          );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.quickTopicSearch)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(l10n.topicSearchIntro),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('topic-search-query'),
                  controller: _controller,
                  decoration: InputDecoration(labelText: l10n.topicSearchQuery),
                  maxLength: 240,
                  autocorrect: false,
                  enableSuggestions: false,
                  enableIMEPersonalizedLearning: false,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _submit(language),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton(
                    onPressed: () => _submit(language),
                    child: Text(l10n.quranSearchAction),
                  ),
                ),
                Text(l10n.quranSearchPrivacyNote),
                const SizedBox(height: 20),
                if (safety)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      outcome!.safetyMessage!,
                      key: const Key('topic-search-safety'),
                    ),
                  )
                else ...[
                  if (outcome?.state == LocalTopicSearchState.clarify)
                    Text(
                      l10n.topicSearchClarify,
                      key: const Key('topic-search-clarify'),
                    ),
                  if (outcome?.state == LocalTopicSearchState.awaitingReview)
                    Text(
                      l10n.topicSearchReviewPending,
                      key: const Key('topic-search-pending'),
                    ),
                  if (result != null) ...[
                    Text(result.whyShown),
                    if (result.safetyNotice case final notice?) Text(notice),
                    for (final verse in result.verses)
                      ListTile(
                        key: ValueKey('topic-verse-${verse.key}'),
                        title: Text(
                          '${l10n.quranSearchOpenVerse} · ${verse.key}',
                        ),
                        onTap: () => Navigator.of(context).pop(
                          QuranAddress(surah: verse.sura, ayah: verse.ayah),
                        ),
                      ),
                  ],
                  const SizedBox(height: 12),
                  Text(l10n.topicSearchChoose),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final theme in themes)
                        ActionChip(
                          key: ValueKey('topic-choice-${theme.id}'),
                          label: Text(LocalTopicSearch.label(theme, language)),
                          onPressed: () {
                            _controller.clear();
                            setState(
                              () =>
                                  _outcome = _search.choose(theme.id, language),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

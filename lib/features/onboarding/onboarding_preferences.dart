import 'package:islami_hayat/core/storage/storage_boundaries.dart';

/// An allow-listed language code doubles as completion marker: the app cannot
/// persist "done" without also persisting a valid choice.
final class OnboardingPreferences {
  const OnboardingPreferences(this.store);

  final PrivateUserStore store;
  static const languageKey = 'onboarding.language.v1';
  static const supportedLanguages = ['tr', 'en', 'ar'];

  Future<String?> restoreLanguage() async {
    try {
      final code = await store.read(languageKey);
      return supportedLanguages.contains(code) ? code : null;
    } on Object {
      return null;
    }
  }

  Future<void> complete(String languageCode) async {
    if (!supportedLanguages.contains(languageCode)) {
      throw ArgumentError.value(languageCode, 'languageCode');
    }
    await store.write(languageKey, languageCode);
  }
}

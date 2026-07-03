class TranslationService {
  Future<String> translate(
      String text, {
        required String targetLang,
      }) async {
    // DEMO TRANSLATION LOGIC
    await Future.delayed(const Duration(seconds: 1));

    return "[$targetLang] $text";
  }
}
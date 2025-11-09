enum SubtitleLanguage {
  english('en'),
  spanish('es'),
  french('fr'),
  german('de'),
  italian('it');

  const SubtitleLanguage(this.code);

  final String code;

  static SubtitleLanguage fromCode(String code) {
    for (SubtitleLanguage lang in SubtitleLanguage.values) {
      if (lang.code.toLowerCase() == code.toLowerCase()) {
        return lang;
      }
    }
    return SubtitleLanguage.english; // fallback
  }

  static SubtitleLanguage fromLocale(String languageCode,
      [String? countryCode]) {
    if (countryCode != null && countryCode.isNotEmpty) {
      final localeCode =
          '${languageCode.toLowerCase()}-${countryCode.toUpperCase()}';
      for (SubtitleLanguage lang in SubtitleLanguage.values) {
        if (lang.code.toLowerCase() == localeCode.toLowerCase()) {
          return lang;
        }
      }
    }

    // try to match just the language code
    return fromCode(languageCode);
  }

  @override
  String toString() => code;
}

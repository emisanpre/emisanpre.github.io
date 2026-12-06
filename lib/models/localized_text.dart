import 'json_reader.dart';

/// Text in one or more languages, with English as the fallback.
///
/// In JSON it can be written either as a plain string (same text for every
/// language, e.g. proper names or technology names) or as an object keyed by
/// language code: `{"en": "About", "es": "Sobre mí"}`.
class LocalizedText {
  const LocalizedText(this.values);

  /// Same text in every language.
  LocalizedText.all(String text) : values = {fallbackLocale: text};

  static const fallbackLocale = 'en';

  /// Non-empty translations keyed by language code.
  final Map<String, String> values;

  /// Returns the text for [locale], falling back to English, then to any
  /// available translation. Never returns null or an empty string.
  String resolve(String locale) => values[locale] ?? values[fallbackLocale] ?? values.values.first;

  /// Parses a string or a `{lang: text}` map. Blank values are dropped and an
  /// all-blank value parses to null.
  static LocalizedText? parse(Object? value, String path) {
    if (value == null) return null;
    if (value is String) {
      final text = value.trim();
      return text.isEmpty ? null : LocalizedText.all(text);
    }
    if (value is Map) {
      final values = <String, String>{};
      for (final MapEntry(:key, :value) in value.entries) {
        if (value == null) continue;
        if (value is! String) {
          throw PortfolioFormatException('$path.$key', 'expected text for language "$key"');
        }
        final text = value.trim();
        if (text.isNotEmpty) values[key as String] = text;
      }
      return values.isEmpty ? null : LocalizedText(values);
    }
    throw PortfolioFormatException(path, 'expected text or an object like {"en": "...", "es": "..."}');
  }
}

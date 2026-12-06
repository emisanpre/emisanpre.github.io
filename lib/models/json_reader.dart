/// Small helpers to read untyped JSON safely and report clear errors.
///
/// Every reader takes a `path` (e.g. `projects.items[2].title`) so that a
/// malformed `content/portfolio.json` fails the build with a message that points
/// at the exact field to fix.
library;

import 'localized_text.dart';

/// Thrown when `portfolio.json` doesn't match the expected schema.
class PortfolioFormatException implements Exception {
  PortfolioFormatException(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => 'Invalid portfolio.json at "$path": $message';
}

/// Typed, path-aware view over a JSON object.
class JsonReader {
  JsonReader(this.json, this.path);

  /// Wraps [value], which must be a JSON object (or null → empty object).
  factory JsonReader.of(Object? value, String path) {
    if (value == null) return JsonReader(const {}, path);
    if (value is Map<String, Object?>) return JsonReader(value, path);
    if (value is Map) return JsonReader(value.cast<String, Object?>(), path);
    throw PortfolioFormatException(path, 'expected an object, got ${_typeName(value)}');
  }

  final Map<String, Object?> json;
  final String path;

  String _p(String key) => path.isEmpty ? key : '$path.$key';

  bool has(String key) => json[key] != null;

  JsonReader object(String key) => JsonReader.of(json[key], _p(key));

  JsonReader? optionalObject(String key) => has(key) ? object(key) : null;

  String string(String key) {
    final value = optionalString(key);
    if (value == null) throw PortfolioFormatException(_p(key), 'required text is missing or empty');
    return value;
  }

  /// Returns a trimmed string, or null when the key is absent, null or blank.
  String? optionalString(String key) {
    final value = json[key];
    if (value == null) return null;
    if (value is! String) throw PortfolioFormatException(_p(key), 'expected text, got ${_typeName(value)}');
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool boolean(String key, {required bool fallback}) {
    final value = json[key];
    if (value == null) return fallback;
    if (value is! bool) throw PortfolioFormatException(_p(key), 'expected true/false, got ${_typeName(value)}');
    return value;
  }

  LocalizedText text(String key) {
    final value = optionalText(key);
    if (value == null) throw PortfolioFormatException(_p(key), 'required text is missing or empty');
    return value;
  }

  LocalizedText? optionalText(String key) => LocalizedText.parse(json[key], _p(key));

  List<String> strings(String key) {
    return list(key, (value, path) {
      if (value is! String) throw PortfolioFormatException(path, 'expected text, got ${_typeName(value)}');
      return value.trim();
    }).where((s) => s.isNotEmpty).toList();
  }

  List<LocalizedText> texts(String key) {
    return [
      for (final t in list(key, (value, path) => LocalizedText.parse(value, path))) ?t,
    ];
  }

  /// Parses a list; a missing key or null is an empty list.
  List<T> list<T>(String key, T Function(Object? value, String path) parse) {
    final value = json[key];
    if (value == null) return const [];
    if (value is! List) throw PortfolioFormatException(_p(key), 'expected a list, got ${_typeName(value)}');
    return [for (var i = 0; i < value.length; i++) parse(value[i], '${_p(key)}[$i]')];
  }

  /// Parses a list of objects with [parse].
  List<T> objects<T>(String key, T Function(JsonReader reader) parse) {
    return list(key, (value, path) => parse(JsonReader.of(value, path)));
  }
}

String _typeName(Object? value) => switch (value) {
  null => 'null',
  String() => 'text',
  num() => 'a number',
  bool() => 'true/false',
  List() => 'a list',
  Map() => 'an object',
  _ => value.runtimeType.toString(),
};

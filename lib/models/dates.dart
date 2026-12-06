/// Formatting for the `YYYY` / `YYYY-MM` dates used in `portfolio.json`.
library;

const _months = {
  'en': ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
  'es': ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'],
};

final _yearMonth = RegExp(r'^(\d{4})-(\d{2})$');

/// `2025-01` → `Jan 2025` / `ene 2025`. `2025` and free text are returned as-is.
String formatDate(String value, String locale) {
  final match = _yearMonth.firstMatch(value);
  if (match == null) return value;
  final month = int.parse(match.group(2)!);
  if (month < 1 || month > 12) return value;
  final names = _months[locale] ?? _months['en']!;
  return '${names[month - 1]} ${match.group(1)}';
}

/// `start — end`, `start — Present`, or just one side when the other is missing.
String? formatRange(
  String? start,
  String? end, {
  required bool current,
  required String presentLabel,
  required String locale,
}) {
  final from = start == null ? null : formatDate(start, locale);
  final to = current ? presentLabel : (end == null ? null : formatDate(end, locale));
  if (from == null) return to;
  if (to == null) return from;
  return '$from — $to';
}

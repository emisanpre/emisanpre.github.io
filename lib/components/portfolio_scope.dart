import 'package:jaspr/jaspr.dart';

import '../models/portfolio.dart';

/// Provides the parsed [Portfolio] and the page [locale] to every section.
class PortfolioScope extends InheritedComponent {
  const PortfolioScope({required this.portfolio, required this.locale, required super.child, super.key});

  final Portfolio portfolio;
  final String locale;

  static PortfolioScope of(BuildContext context) {
    final scope = context.dependOnInheritedComponentOfExactType<PortfolioScope>();
    assert(scope != null, 'No PortfolioScope found in context');
    return scope!;
  }

  /// Resolves [text] for the current locale.
  String t(LocalizedText text) => text.resolve(locale);

  /// Resolves an interface string (see [UiStrings]).
  String ui(String key) => portfolio.ui.get(key, locale);

  @override
  bool updateShouldNotify(PortfolioScope oldComponent) =>
      portfolio != oldComponent.portfolio || locale != oldComponent.locale;
}

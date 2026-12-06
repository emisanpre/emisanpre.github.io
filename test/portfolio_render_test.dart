import 'dart:convert';
import 'dart:io';

import 'package:jaspr/server.dart';
import 'package:portfolio/components/theme_toggle.dart';
import 'package:portfolio/data/portfolio_loader.dart';
import 'package:portfolio/main.server.options.dart';
import 'package:portfolio/models/portfolio.dart';
import 'package:portfolio/pages/portfolio_page.dart';
import 'package:test/test.dart';

/// Renders the page server-side exactly like `jaspr build` does.
Future<String> renderPage(Map<String, Object?> json, {String locale = 'en'}) async {
  final portfolio = Portfolio.fromJson(json);
  final response = await renderComponent(
    Document(
      body: PortfolioPage(portfolio: portfolio, locale: locale),
    ),
  );
  return utf8.decode(response.body);
}

Map<String, Object?> loadJson() => jsonDecode(File(portfolioJsonPath).readAsStringSync()) as Map<String, Object?>;

void main() {
  setUpAll(() => Jaspr.initializeApp(options: defaultServerOptions));

  test('renders JSON content and SEO metadata into the HTML', () async {
    final html = await renderPage(loadJson());
    expect(html, contains('<html lang="en">'));
    expect(html, contains('Emilio Santillana'));
    expect(html, contains('<title>Emilio Santillana | Portfolio</title>'));
    expect(html, contains('property="og:title"'));
    expect(html, contains('id="projects"'));
    expect(html, contains('https://github.com/emisanpre'));
  });

  test('renders the Spanish page with Spanish content', () async {
    final html = await renderPage(loadJson(), locale: 'es');
    expect(html, contains('<html lang="es">'));
    expect(html, contains('Proyecto de ejemplo 1'));
    expect(html, contains('Sobre mí'));
  });

  test('removing a project from the JSON removes it from the HTML', () async {
    final json = loadJson();
    final before = await renderPage(json);
    expect(before, contains('Example project 2'));

    final items = ((json['projects'] as Map)['items'] as List)
      ..removeWhere((p) => (p as Map)['id'] == 'example-project-2');
    expect(items, isNotEmpty);

    final after = await renderPage(json);
    expect(after, isNot(contains('Example project 2')));
    expect(after, contains('Example project 1'));
  });

  test('an empty list hides its section and its nav link', () async {
    final json = loadJson();
    (json['experience'] as Map)['items'] = <Object?>[];
    final html = await renderPage(json);
    expect(html, isNot(contains('id="experience"')));
    expect(html, isNot(contains('href="#experience"')));
    expect(html, contains('id="projects"'));
  });

  test('JSON text is escaped, never rendered as markup', () async {
    final json = loadJson();
    (json['hero'] as Map)['name'] = '<script>alert(1)</script>';
    final html = await renderPage(json);
    expect(html, isNot(contains('<script>alert(1)</script>')));
    expect(html, contains('&lt;script&gt;'));
  });

  test('ships no Jaspr client bundle, only the inline site script', () async {
    final html = await renderPage(loadJson());
    expect(html, isNot(contains('main.client.dart.js')));
    expect(RegExp('<script').allMatches(html).length, 1);
    expect(html, contains("localStorage.setItem(key, next)"));
    expect(siteScript, isNot(contains('</script')));
  });

  test('theme toggle has action labels for both themes in each locale', () async {
    final en = await renderPage(loadJson());
    expect(en, contains('data-theme-toggle'));
    expect(en, contains('type="button"'));
    expect(en, isNot(contains('aria-pressed')));
    for (final text in [
      'theme-action-to-light',
      'theme-action-to-dark',
      '>Light<',
      '>Dark<',
      'Switch to light theme',
      'Switch to dark theme',
    ]) {
      expect(en, contains(text));
    }
    final es = await renderPage(loadJson(), locale: 'es');
    for (final text in ['>Claro<', '>Oscuro<', 'Cambiar a tema claro', 'Cambiar a tema oscuro']) {
      expect(es, contains(text));
    }
  });

  test('CSS shows the action matching the active theme', () async {
    final html = await renderPage(loadJson());
    expect(html, contains(':root[data-theme="light"] .theme-action-to-light'));
    expect(html, contains(':root[data-theme="light"] .theme-action-to-dark'));
  });

  test('social preview tags use absolute URLs', () async {
    final html = await renderPage(loadJson());
    const image = 'https://emisanpre.github.io/images/og-image.png';
    expect(html, contains('property="og:image" content="$image"'));
    expect(html, contains('name="twitter:image" content="$image"'));
    expect(html, contains('name="twitter:card" content="summary_large_image"'));
    expect(html, contains('property="og:image:alt"'));
  });

  test('without ogImage the card falls back to summary and no image tags', () async {
    final json = loadJson();
    ((json['site'] as Map)['seo'] as Map).remove('ogImage');
    final html = await renderPage(json);
    expect(html, contains('name="twitter:card" content="summary"'));
    expect(html, isNot(contains('og:image')));
    expect(html, isNot(contains('twitter:image')));
  });
}

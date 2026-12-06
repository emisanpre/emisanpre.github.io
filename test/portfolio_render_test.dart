import 'dart:convert';
import 'dart:io';

import 'package:jaspr/server.dart';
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
}

import 'dart:convert';
import 'dart:io';

import 'package:portfolio/data/portfolio_loader.dart';
import 'package:portfolio/models/dates.dart';
import 'package:portfolio/models/portfolio.dart';
import 'package:test/test.dart';

/// Minimal valid document: only the required fields.
Map<String, Object?> minimalJson() => {
  'site': {
    'brand': 'TEST.EXE',
    'url': 'https://example.com/',
    'seo': {'title': 'Title', 'description': 'Description'},
  },
  'hero': {'name': 'Test Name', 'role': 'Developer'},
};

void main() {
  group('content/portfolio.json', () {
    test('parses and has the expected sections', () {
      final portfolio = loadPortfolio();
      expect(portfolio.hero.name, 'Emilio Santillana');
      expect(portfolio.site.locales, ['en', 'es']);
      expect(portfolio.projects.items, isNotEmpty);
      expect(portfolio.visibleSectionIds, containsAll(['about', 'skills', 'projects', 'contact']));
    });

    test('contains no real-looking email address', () {
      final portfolio = loadPortfolio();
      expect(portfolio.contact.email, anyOf(isNull, 'tu-email@ejemplo.com'));
    });

    test('is valid JSON with unique project and experience ids', () {
      final json = jsonDecode(File(portfolioJsonPath).readAsStringSync()) as Map<String, Object?>;
      final portfolio = Portfolio.fromJson(json);
      final projectIds = portfolio.projects.items.map((p) => p.id).toList();
      expect(projectIds.toSet().length, projectIds.length);
      final experienceIds = portfolio.experience.items.map((e) => e.id).toList();
      expect(experienceIds.toSet().length, experienceIds.length);
    });
  });

  group('Portfolio.fromJson', () {
    test('accepts a minimal document and hides every optional section', () {
      final portfolio = Portfolio.fromJson(minimalJson());
      expect(portfolio.site.url, 'https://example.com');
      expect(portfolio.site.defaultLocale, 'en');
      expect(portfolio.site.locales, ['en']);
      expect(portfolio.visibleSectionIds, isEmpty);
      expect(portfolio.visibleNavigation, isEmpty);
      expect(portfolio.hero.artwork, isNull);
      expect(portfolio.footer.copyrightName, isNull);
    });

    test('empty lists hide their section; disabled sections are hidden', () {
      final json = minimalJson()
        ..['projects'] = {'items': <Object?>[]}
        ..['skills'] = {
          'enabled': false,
          'groups': [
            {
              'id': 'a',
              'title': 'A',
              'skills': ['Dart'],
            },
          ],
        }
        ..['experience'] = {'items': <Object?>[]}
        ..['navigation'] = [
          {'id': 'projects', 'label': 'Projects'},
          {'id': 'skills', 'label': 'Skills'},
        ];
      final portfolio = Portfolio.fromJson(json);
      expect(portfolio.projects.isVisible, isFalse);
      expect(portfolio.skills.isVisible, isFalse);
      expect(portfolio.experience.isVisible, isFalse);
      expect(portfolio.visibleNavigation, isEmpty);
    });

    test('experience with no items but an emptyMessage stays visible', () {
      final json = minimalJson()..['experience'] = {'emptyMessage': 'Coming soon', 'items': <Object?>[]};
      expect(Portfolio.fromJson(json).experience.isVisible, isTrue);
    });

    test('optional project fields can be omitted', () {
      final json = minimalJson()
        ..['projects'] = {
          'items': [
            {'id': 'p1', 'title': 'P1', 'summary': 'S'},
          ],
        };
      final project = Portfolio.fromJson(json).projects.items.single;
      expect(project.image, isNull);
      expect(project.demoUrl, isNull);
      expect(project.repositoryUrl, isNull);
      expect(project.technologies, isEmpty);
      expect(project.highlights, isEmpty);
      expect(project.featured, isFalse);
    });

    test('unsafe URLs are dropped, safe ones kept', () {
      final json = minimalJson()
        ..['projects'] = {
          'items': [
            {
              'id': 'p1',
              'title': 'P1',
              'summary': 'S',
              'links': {'demo': 'javascript:alert(1)', 'repository': 'https://github.com/x/y'},
              'image': {'src': 'data:image/png;base64,AAAA'},
            },
          ],
        }
        ..['contact'] = {
          'email': 'not-an-email',
          'socials': [
            {'id': 'gh', 'label': 'GitHub', 'url': 'https://github.com/x'},
            {'id': 'bad', 'label': 'Bad', 'url': 'ftp://example.com'},
          ],
        };
      final portfolio = Portfolio.fromJson(json);
      final project = portfolio.projects.items.single;
      expect(project.demoUrl, isNull);
      expect(project.repositoryUrl, 'https://github.com/x/y');
      expect(project.image, isNull);
      expect(portfolio.contact.email, isNull);
      expect(portfolio.contact.socials.map((s) => s.id), ['gh']);
    });

    test('missing required field reports the JSON path', () {
      final json = minimalJson()
        ..['projects'] = {
          'items': [
            {'id': 'p1', 'summary': 'S'},
          ],
        };
      expect(
        () => Portfolio.fromJson(json),
        throwsA(
          isA<PortfolioFormatException>().having((e) => e.path, 'path', 'projects.items[0].title'),
        ),
      );
    });

    test('wrong type reports the JSON path', () {
      final json = minimalJson()..['skills'] = {'groups': 'Dart'};
      expect(
        () => Portfolio.fromJson(json),
        throwsA(isA<PortfolioFormatException>().having((e) => e.path, 'path', 'skills.groups')),
      );
    });

    test('UI strings fall back to built-in defaults and can be overridden', () {
      final json = minimalJson()
        ..['ui'] = {
          'present': {'en': 'Now', 'es': 'Ahora'},
        };
      final ui = Portfolio.fromJson(json).ui;
      expect(ui.get('present', 'es'), 'Ahora');
      expect(ui.get('sourceCode', 'es'), 'Código fuente');
    });

    test('default locale is listed first', () {
      final json = minimalJson();
      (json['site'] as Map<String, Object?>)
        ..['defaultLocale'] = 'es'
        ..['locales'] = ['en', 'es'];
      final site = Portfolio.fromJson(json).site;
      expect(site.locales, ['es', 'en']);
      expect(site.pathFor('es'), '/');
      expect(site.pathFor('en'), '/en/');
      expect(site.routeFor('en'), '/en');
    });
  });

  group('LocalizedText', () {
    test('plain string applies to every locale', () {
      final text = LocalizedText.parse('Flutter', 'x')!;
      expect(text.resolve('en'), 'Flutter');
      expect(text.resolve('es'), 'Flutter');
    });

    test('missing or blank translation falls back to English', () {
      final text = LocalizedText.parse({'en': 'About', 'es': '  '}, 'x')!;
      expect(text.resolve('es'), 'About');
    });

    test('all-blank value parses to null', () {
      expect(LocalizedText.parse({'en': '', 'es': ''}, 'x'), isNull);
      expect(LocalizedText.parse('   ', 'x'), isNull);
    });
  });

  group('safeUrl', () {
    test('accepts http(s), mailto and root-relative paths', () {
      expect(safeUrl('https://github.com/emisanpre'), isNotNull);
      expect(safeUrl('mailto:a@b.co'), isNotNull);
      expect(safeUrl('/images/a.png'), '/images/a.png');
    });

    test('rejects scripts, protocol-relative and junk', () {
      expect(safeUrl('javascript:alert(1)'), isNull);
      expect(safeUrl('//evil.com/x'), isNull);
      expect(safeUrl('not a url'), isNull);
      expect(safeUrl(null), isNull);
    });
  });

  group('dates', () {
    test('formats YYYY-MM per locale and keeps other text', () {
      expect(formatDate('2025-01', 'en'), 'Jan 2025');
      expect(formatDate('2025-08', 'es'), 'ago 2025');
      expect(formatDate('2025', 'en'), '2025');
      expect(formatDate('Spring 2024', 'en'), 'Spring 2024');
    });

    test('formats ranges', () {
      String? range(String? s, String? e, {bool current = false}) =>
          formatRange(s, e, current: current, presentLabel: 'Present', locale: 'en');
      expect(range('2024-03', null, current: true), 'Mar 2024 — Present');
      expect(range('2020', '2024'), '2020 — 2024');
      expect(range('2020', null), '2020');
      expect(range(null, null), isNull);
    });
  });
}

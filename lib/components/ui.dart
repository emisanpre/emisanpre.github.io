import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../constants/theme.dart';
import '../models/portfolio.dart';
import 'portfolio_scope.dart';

/// Section wrapper: landmark, decorative `0N // CODE` label and heading.
class SectionFrame extends StatelessComponent {
  const SectionFrame({required this.id, required this.index, required this.title, required this.child, super.key});

  final String id;
  final int index;
  final String title;
  final Component child;

  @override
  Component build(BuildContext context) {
    return section(
      id: id,
      classes: 'section',
      attributes: {'aria-labelledby': '$id-title'},
      [
        div(classes: 'container', [
          p(
            classes: 'section-code',
            attributes: {'aria-hidden': 'true'},
            [
              .text('${index.toString().padLeft(2, '0')} // ${id.toUpperCase()}'),
            ],
          ),
          h2(id: '$id-title', classes: 'section-title', [.text(title)]),
          child,
        ]),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.section').styles(padding: .symmetric(vertical: 5.rem)),
    css('.section-code').styles(
      margin: .only(bottom: 0.75.rem),
      color: Tokens.primary,
      fontFamily: Fonts.pixel,
      fontSize: 0.625.rem,
      letterSpacing: 0.1.em,
    ),
    css('.section-title').styles(
      margin: .only(bottom: 2.5.rem),
      fontSize: 2.25.rem,
      fontWeight: .w700,
    ),
    css.media(MediaQuery.screen(maxWidth: mobileMax), [
      css('.section').styles(padding: .symmetric(vertical: 3.5.rem)),
      css('.section-title').styles(
        margin: .only(bottom: 1.75.rem),
        fontSize: 1.75.rem,
      ),
    ]),
  ];
}

/// Compact list of technology tags.
class TagList extends StatelessComponent {
  const TagList(this.tags, {this.label, super.key});

  final List<String> tags;

  /// Accessible name for the list.
  final String? label;

  @override
  Component build(BuildContext context) {
    if (tags.isEmpty) return const Component.empty();
    return ul(
      classes: 'tags',
      attributes: {'aria-label': ?label},
      [
        for (final tag in tags) li(classes: 'tag', [.text(tag)]),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.tags').styles(
      display: .flex,
      padding: .zero,
      margin: .zero,
      listStyle: .none,
      flexWrap: .wrap,
      gap: .all(0.5.rem),
    ),
    css('.tag').styles(
      padding: .symmetric(horizontal: 0.6.rem, vertical: 0.25.rem),
      border: .all(color: Tokens.border, width: 1.px),
      color: Tokens.secondary,
      fontFamily: Fonts.mono,
      fontSize: 0.8.rem,
      lineHeight: Unit.expression('1.5'),
      backgroundColor: Tokens.surfaceElevated,
    ),
  ];
}

/// Link that opens external URLs in a new tab with the right `rel`, and
/// announces it to screen readers.
class SmartLink extends StatelessComponent {
  const SmartLink({required this.href, required this.children, this.classes, this.label, super.key});

  final String href;
  final List<Component> children;
  final String? classes;

  /// Overrides the accessible name.
  final String? label;

  @override
  Component build(BuildContext context) {
    final external = isExternalUrl(href);
    final scope = PortfolioScope.of(context);
    return a(
      href: href,
      classes: classes,
      target: external ? Target.blank : null,
      attributes: {
        if (external) 'rel': 'noopener noreferrer',
        'aria-label': ?label,
      },
      [
        ...children,
        if (external) span(classes: 'sr-only', [.text(' ${scope.ui('opensInNewTab')}')]),
        if (external) span(classes: 'ext-icon', attributes: {'aria-hidden': 'true'}, [.text(' ↗')]),
      ],
    );
  }
}

/// Neon button-style link.
class ButtonLink extends StatelessComponent {
  const ButtonLink({required this.href, required this.text, this.primary = true, super.key});

  final String href;
  final String text;
  final bool primary;

  @override
  Component build(BuildContext context) {
    return SmartLink(href: href, classes: primary ? 'btn btn-primary' : 'btn btn-secondary', children: [.text(text)]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.btn').styles(
      display: .inlineFlex,
      minHeight: 44.px,
      padding: .symmetric(horizontal: 1.25.rem, vertical: 0.6.rem),
      border: .all(color: Tokens.primary, width: 2.px),
      alignItems: .center,
      gap: .all(0.25.rem),
      fontFamily: Fonts.mono,
      fontSize: 0.9.rem,
      fontWeight: .w700,
      textDecoration: TextDecoration.none,
      textTransform: .upperCase,
      letterSpacing: 0.04.em,
      raw: {'transition': 'box-shadow 0.2s ease, transform 0.2s ease, background-color 0.2s ease'},
    ),
    css('.btn-primary').styles(color: Colors.white, backgroundColor: Tokens.primary),
    css('.btn-secondary').styles(color: Tokens.textPrimary, backgroundColor: Colors.transparent),
    css('.btn:hover').styles(
      transform: .translate(y: Unit.pixels(-2)),
      raw: {'box-shadow': '0 0 18px var(--glow), 4px 4px 0 var(--secondary)'},
    ),
    css('.btn-primary:hover').styles(color: Colors.white),
    css('.btn-secondary:hover').styles(color: Tokens.textPrimary),
  ];
}

/// Paragraphs split on blank lines.
List<Component> paragraphs(String text, {String? classes}) => [
  for (final para in text.split(RegExp(r'\n\s*\n')))
    if (para.trim().isNotEmpty) p(classes: classes, [.text(para.trim())]),
];

/// Image from JSON with localized alt text (empty alt = decorative).
Component portfolioImage(ImageRef image, PortfolioScope scope, {String? classes, bool lazy = true}) {
  return img(
    src: image.src,
    alt: image.alt == null ? '' : scope.t(image.alt!),
    width: image.width,
    height: image.height,
    loading: lazy ? MediaLoading.lazy : null,
    classes: classes,
  );
}

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../constants/theme.dart';
import 'portfolio_scope.dart';
import 'theme_toggle.dart';

/// Sticky header: brand, section anchors, EN/ES links and theme toggle.
///
/// Static HTML. The mobile menu is a native `<details>` element, so it works
/// without JavaScript.
class SiteHeader extends StatelessComponent {
  const SiteHeader({super.key});

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final portfolio = scope.portfolio;
    final navItems = portfolio.visibleNavigation;

    Component navList(String classes) => ul(classes: classes, [
      for (final item in navItems)
        li([
          a(href: '#${item.id}', classes: 'nav-link', [.text(scope.t(item.label))]),
        ]),
    ]);

    return header(classes: 'site-header', [
      div(classes: 'container header-inner', [
        a(href: '#top', classes: 'brand', [.text(portfolio.site.brand)]),
        nav(
          classes: 'nav-desktop',
          attributes: {'aria-label': scope.ui('mainNavigation')},
          [navList('nav-list')],
        ),
        div(classes: 'header-controls', [
          if (portfolio.site.locales.length > 1) const LanguageSwitch(),
          ThemeToggle(
            label: scope.ui('toggleTheme'),
            darkLabel: scope.ui('themeDark'),
            lightLabel: scope.ui('themeLight'),
          ),
          if (navItems.isNotEmpty)
            details(classes: 'nav-mobile', [
              summary(classes: 'nav-mobile-button', [
                span(attributes: {'aria-hidden': 'true'}, [.text('≡')]),
                span(classes: 'menu-text', [.text(scope.ui('menu'))]),
              ]),
              nav(
                classes: 'nav-mobile-panel',
                attributes: {'aria-label': scope.ui('mainNavigation')},
                [navList('nav-mobile-list')],
              ),
            ]),
        ]),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.site-header').styles(
      position: .sticky(top: .zero),
      zIndex: ZIndex(50),
      border: .only(
        bottom: BorderSide(color: Tokens.border, width: 1.px),
      ),
      raw: {
        'background': 'color-mix(in srgb, var(--background) 85%, transparent)',
        'backdrop-filter': 'blur(10px)',
        '-webkit-backdrop-filter': 'blur(10px)',
      },
    ),
    css('.header-inner').styles(
      display: .flex,
      minHeight: 4.rem,
      alignItems: .center,
      justifyContent: .spaceBetween,
      gap: .all(1.rem),
    ),
    css('.brand').styles(
      color: Tokens.textPrimary,
      fontFamily: Fonts.pixel,
      fontSize: 0.8.rem,
      textDecoration: TextDecoration.none,
      letterSpacing: 0.05.em,
      textShadow: TextShadow(offsetX: 2.px, offsetY: 2.px, color: Tokens.primary),
    ),
    css('.brand:hover').styles(
      color: Tokens.textPrimary,
      animation: Animation(name: 'brand-glitch', duration: 400.ms, curve: .stepEnd),
    ),
    css.keyframes('brand-glitch', {
      '0%': Styles(transform: .translate(x: 1.px)),
      '25%': Styles(
        transform: .translate(x: Unit.pixels(-2)),
        raw: {'text-shadow': '-2px 0 var(--secondary)'},
      ),
      '50%': Styles(
        transform: .translate(x: 2.px),
        raw: {'text-shadow': '2px 0 var(--highlight)'},
      ),
      '100%': Styles(transform: .translate(x: .zero)),
    }),
    css('.nav-list, .nav-mobile-list').styles(
      display: .flex,
      padding: .zero,
      margin: .zero,
      listStyle: .none,
      gap: .all(0.25.rem),
    ),
    css('.nav-link').styles(
      display: .inlineFlex,
      minHeight: 44.px,
      padding: .symmetric(horizontal: 0.75.rem),
      alignItems: .center,
      color: Tokens.textSecondary,
      fontFamily: Fonts.heading,
      fontSize: 0.95.rem,
      fontWeight: .w500,
      textDecoration: TextDecoration.none,
    ),
    css('.nav-link:hover').styles(color: Tokens.primary),
    css('.header-controls').styles(display: .flex, alignItems: .center, gap: .all(0.5.rem)),
    css('.nav-mobile').styles(display: .none, position: .relative()),
    css('.nav-mobile-button').styles(
      display: .flex,
      minWidth: 44.px,
      minHeight: 44.px,
      padding: .symmetric(horizontal: 0.75.rem),
      border: .all(color: Tokens.border, width: 1.px),
      cursor: .pointer,
      alignItems: .center,
      gap: .all(0.4.rem),
      color: Tokens.textPrimary,
      fontFamily: Fonts.mono,
      fontSize: 0.85.rem,
      backgroundColor: Tokens.surface,
      raw: {'list-style': 'none'},
    ),
    css('.nav-mobile-button::-webkit-details-marker').styles(display: .none),
    css('.nav-mobile[open] .nav-mobile-button').styles(
      border: .all(color: Tokens.primary, width: 1.px),
    ),
    css('.nav-mobile-panel').styles(
      position: .absolute(top: 3.25.rem, right: .zero),
      minWidth: 13.rem,
      padding: .all(0.5.rem),
      border: .all(color: Tokens.primary, width: 1.px),
      backgroundColor: Tokens.surface,
      raw: {'box-shadow': '0 0 24px var(--glow)'},
    ),
    css('.nav-mobile-list').styles(flexDirection: .column),
    css('.nav-mobile-list .nav-link').styles(width: 100.percent),
    css.media(MediaQuery.screen(maxWidth: tabletMax), [
      css('.nav-desktop').styles(display: .none),
      css('.nav-mobile').styles(display: .block),
    ]),
    css.media(MediaQuery.screen(maxWidth: mobileMax), [
      css('.header-inner').styles(gap: .all(0.5.rem)),
      css('.header-controls').styles(gap: .all(0.35.rem)),
      css('.brand').styles(fontSize: 0.6.rem),
      // Icon-only menu button on phones; the label stays for screen readers.
      css('.menu-text').styles(
        position: .absolute(),
        width: 1.px,
        height: 1.px,
        overflow: .hidden,
        raw: {'clip': 'rect(0, 0, 0, 0)'},
      ),
      css('.nav-mobile-button').styles(justifyContent: .center, fontSize: 1.25.rem),
    ]),
  ];
}

/// Links to the same page in the other languages (one pre-rendered page per
/// locale: `/` and `/es`), so switching language needs no JavaScript.
class LanguageSwitch extends StatelessComponent {
  const LanguageSwitch({super.key});

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final site = scope.portfolio.site;
    return nav(
      classes: 'lang-switch',
      attributes: {'aria-label': scope.ui('language')},
      [
        for (final locale in site.locales)
          a(
            href: site.pathFor(locale),
            classes: locale == scope.locale ? 'lang-link active' : 'lang-link',
            attributes: {
              'hreflang': locale,
              'lang': locale,
              if (locale == scope.locale) 'aria-current': 'page',
            },
            [.text(locale.toUpperCase())],
          ),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.lang-switch').styles(
      display: .flex,
      border: .all(color: Tokens.border, width: 1.px),
      backgroundColor: Tokens.surface,
    ),
    css('.lang-link').styles(
      display: .inlineFlex,
      minWidth: 44.px,
      minHeight: 44.px,
      alignItems: .center,
      justifyContent: .center,
      color: Tokens.textSecondary,
      fontFamily: Fonts.mono,
      fontSize: 0.8.rem,
      textDecoration: TextDecoration.none,
    ),
    css('.lang-link.active').styles(color: Colors.white, backgroundColor: Tokens.primary),
  ];
}

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/portfolio_scope.dart';
import '../components/ui.dart';
import '../constants/theme.dart';

/// Hero: eyebrow, name, role, intro, CTAs, artwork and an optional HUD card.
class HeroSection extends StatelessComponent {
  const HeroSection({super.key});

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final hero = scope.portfolio.hero;
    final tagline = scope.portfolio.site.tagline;
    final visible = scope.portfolio.visibleSectionIds;

    // Only render CTAs that point at something that exists.
    String? ctaHref(String? href) {
      if (href == null) return null;
      if (href.startsWith('#') && !visible.contains(href.substring(1))) return null;
      return href;
    }

    final primaryHref = ctaHref(hero.primaryCta?.href);
    final secondaryHref = ctaHref(hero.secondaryCta?.href);

    return section(
      classes: 'hero',
      attributes: {'aria-labelledby': 'hero-name'},
      [
        div(classes: 'container hero-grid', [
          div(classes: 'hero-copy', [
            if (hero.eyebrow != null) p(classes: 'hero-eyebrow', [.text(scope.t(hero.eyebrow!))]),
            h1(id: 'hero-name', classes: 'hero-name', [.text(hero.name)]),
            p(classes: 'hero-role', [
              span(classes: 'hero-prompt', attributes: {'aria-hidden': 'true'}, [.text('> ')]),
              .text(scope.t(hero.role)),
            ]),
            if (hero.description != null) p(classes: 'hero-description', [.text(scope.t(hero.description!))]),
            if (tagline != null) p(classes: 'hero-tagline', [.text(scope.t(tagline))]),
            if (hero.availability != null)
              p(classes: 'status-badge', [
                span(classes: 'status-dot', attributes: {'aria-hidden': 'true'}, []),
                .text(scope.t(hero.availability!)),
              ]),
            if (primaryHref != null || secondaryHref != null)
              div(classes: 'hero-actions', [
                if (primaryHref != null) ButtonLink(href: primaryHref, text: scope.t(hero.primaryCta!.label)),
                if (secondaryHref != null)
                  ButtonLink(href: secondaryHref, text: scope.t(hero.secondaryCta!.label), primary: false),
              ]),
          ]),
          if (hero.artwork != null || hero.status.isNotEmpty)
            div(classes: 'hero-visual', [
              if (hero.artwork != null)
                div(classes: 'hero-art', [portfolioImage(hero.artwork!, scope, classes: 'pixel', lazy: false)]),
              if (hero.status.isNotEmpty)
                dl(classes: 'hud', [
                  for (final row in hero.status)
                    div(classes: 'hud-row', [
                      dt([.text(scope.t(row.label))]),
                      dd([.text(scope.t(row.value))]),
                    ]),
                ]),
            ]),
        ]),
        div(classes: 'hero-skyline', attributes: {'aria-hidden': 'true'}, []),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.hero').styles(
      position: .relative(),
      overflow: .hidden,
      padding: .only(top: 5.rem, bottom: 7.rem),
      raw: {
        'background':
            'radial-gradient(ellipse at 75% 30%, var(--glow), transparent 55%), '
            'radial-gradient(ellipse at 10% 90%, color-mix(in srgb, var(--secondary) 18%, transparent), transparent 50%)',
      },
    ),
    css('.hero-skyline').styles(
      position: .absolute(left: .zero, right: .zero, bottom: .zero),
      height: 7.rem,
      opacity: 0.55,
      pointerEvents: .none,
      raw: {
        'background': 'url("/images/skyline.svg") repeat-x bottom / auto 100%',
        'image-rendering': 'pixelated',
      },
    ),
    css(':root[data-theme="light"] .hero-skyline').styles(opacity: 0.25),
    css('.hero-grid').styles(
      display: .grid,
      position: .relative(),
      zIndex: ZIndex(1),
      alignItems: .center,
      gap: .all(3.rem),
      raw: {'grid-template-columns': 'minmax(0, 1.3fr) minmax(0, 1fr)'},
    ),
    css('.hero-copy').styles(display: .flex, flexDirection: .column, gap: .all(1.rem)),
    css('.hero-eyebrow').styles(
      color: Tokens.secondary,
      fontFamily: Fonts.pixel,
      fontSize: 0.65.rem,
      lineHeight: Unit.expression('1.8'),
      letterSpacing: 0.08.em,
    ),
    css('.hero-name').styles(
      fontSize: Unit.expression('clamp(2.5rem, 6vw, 4.25rem)'),
      fontWeight: .w700,
      letterSpacing: Unit.expression('-0.02em'),
      raw: {'text-shadow': '0 0 28px var(--glow)'},
    ),
    css('.hero-role').styles(color: Tokens.primary, fontFamily: Fonts.mono, fontSize: 1.25.rem, fontWeight: .w700),
    css('.hero-prompt').styles(color: Tokens.secondary),
    css('.hero-description').styles(maxWidth: 38.rem, color: Tokens.textSecondary, fontSize: 1.15.rem),
    css('.hero-tagline').styles(color: Tokens.textSecondary, fontFamily: Fonts.mono, fontSize: 0.9.rem),
    css('.status-badge').styles(
      display: .inlineFlex,
      padding: .symmetric(horizontal: 0.75.rem, vertical: 0.35.rem),
      border: .all(color: Tokens.success, width: 1.px),
      alignItems: .center,
      alignSelf: .flexStart,
      gap: .all(0.5.rem),
      color: Tokens.success,
      fontFamily: Fonts.mono,
      fontSize: 0.85.rem,
    ),
    css('.status-dot').styles(
      width: 0.6.rem,
      height: 0.6.rem,
      backgroundColor: Tokens.success,
      raw: {'box-shadow': '0 0 8px var(--success)'},
    ),
    css('.hero-actions').styles(
      display: .flex,
      margin: .only(top: 0.75.rem),
      flexWrap: .wrap,
      gap: .all(0.75.rem),
    ),
    css('.hero-visual').styles(display: .flex, flexDirection: .column, alignItems: .center, gap: .all(1.5.rem)),
    css('.hero-art').styles(
      width: 100.percent,
      maxWidth: 22.rem,
      animation: Animation(name: 'hero-float', duration: 6.seconds, curve: .easeInOut, count: double.infinity),
      raw: {'filter': 'drop-shadow(0 0 24px var(--glow))'},
    ),
    css('.hero-art img').styles(width: 100.percent),
    css('.pixel').styles(raw: {'image-rendering': 'pixelated'}),
    css.keyframes('hero-float', {
      '0%, 100%': Styles(transform: .translate(y: .zero)),
      '50%': Styles(transform: .translate(y: Unit.pixels(-10))),
    }),
    css('.hud').styles(
      width: 100.percent,
      maxWidth: 22.rem,
      padding: .all(1.rem),
      margin: .zero,
      border: .all(color: Tokens.border, width: 1.px),
      fontFamily: Fonts.mono,
      fontSize: 0.8.rem,
      backgroundColor: Tokens.surface,
      raw: {'box-shadow': '4px 4px 0 var(--primary)'},
    ),
    css('.hud-row').styles(
      display: .flex,
      padding: .symmetric(vertical: 0.3.rem),
      justifyContent: .spaceBetween,
      gap: .all(1.rem),
    ),
    css('.hud dt').styles(color: Tokens.textSecondary, textTransform: .upperCase),
    css(
      '.hud dd',
    ).styles(margin: .zero, color: Tokens.textPrimary, textAlign: .right, raw: {'overflow-wrap': 'anywhere'}),
    css.media(MediaQuery.screen(maxWidth: tabletMax), [
      css('.hero-grid').styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
      css('.hero').styles(
        padding: .only(top: 3.rem, bottom: 6.rem),
      ),
      css('.hero-art').styles(maxWidth: 15.rem),
    ]),
  ];
}

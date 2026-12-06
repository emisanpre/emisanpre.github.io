import 'package:jaspr/dom.dart';

/// Design tokens (see DESIGN.md §2). Components reference these CSS variables
/// through the constants below; hex values live only in [styles].
abstract final class Tokens {
  static const background = Color.variable('--background');
  static const surface = Color.variable('--surface');
  static const surfaceElevated = Color.variable('--surface-elevated');
  static const textPrimary = Color.variable('--text-primary');
  static const textSecondary = Color.variable('--text-secondary');
  static const border = Color.variable('--border');
  static const primary = Color.variable('--primary');
  static const secondary = Color.variable('--secondary');
  static const highlight = Color.variable('--highlight');
  static const success = Color.variable('--success');
  static const glow = Color.variable('--glow');
}

abstract final class Fonts {
  /// Tiny labels, section codes, short accents only. Never body copy.
  static const pixel = FontFamily.list([FontFamily('Press Start 2P'), FontFamilies.monospace]);

  /// Headings and navigation.
  static const heading = FontFamily.list([
    FontFamily('Space Grotesk'),
    FontFamilies.uiSansSerif,
    FontFamilies.sansSerif,
  ]);

  /// Body copy.
  static const body = heading;

  /// Dates, metadata, technical tags.
  static const mono = FontFamily.list([FontFamily('JetBrains Mono'), FontFamilies.uiMonospace, FontFamilies.monospace]);
}

/// Max content width (DESIGN.md §5).
final contentWidth = 1180.px;

/// Breakpoints.
final mobileMax = 720.px;
final tabletMax = 1024.px;

const _dark = {
  '--background': '#090914',
  '--surface': '#141428',
  '--surface-elevated': '#1C1B35',
  '--text-primary': '#E5E7EB',
  '--text-secondary': '#A6A6BD',
  '--border': '#34324F',
  '--primary': '#A855F7',
  '--secondary': '#38BDF8',
  '--highlight': '#F472B6',
  '--success': '#4ADE80',
  '--glow': 'rgba(168, 85, 247, 0.35)',
  'color-scheme': 'dark',
};

const _light = {
  '--background': '#F4F2FA',
  '--surface': '#FFFFFF',
  '--surface-elevated': '#ECEAF5',
  '--text-primary': '#171526',
  '--text-secondary': '#5D5B70',
  '--border': '#D8D4E7',
  '--primary': '#7E22CE',
  '--secondary': '#0369A1',
  '--highlight': '#BE185D',
  '--success': '#15803D',
  '--glow': 'rgba(126, 34, 206, 0.18)',
  'color-scheme': 'light',
};

/// Global CSS styles, rendered automatically through the @css annotation.
@css
List<StyleRule> get styles => [
  // Dark is the default/signature theme; `data-theme="light"` on <html> switches.
  css(':root').styles(raw: _dark),
  css(':root[data-theme="light"]').styles(raw: _light),
  // Without JavaScript (no data-theme attribute), follow the system preference.
  css.media(MediaQuery.screen(prefersColorScheme: .light), [
    css(':root:not([data-theme])').styles(raw: _light),
  ]),
  css('*, *::before, *::after').styles(boxSizing: .borderBox),
  css('html').styles(
    raw: {'scroll-behavior': 'smooth', 'scroll-padding-top': '5rem'},
  ),
  css('body').styles(
    minHeight: 100.vh,
    margin: .zero,
    color: Tokens.textPrimary,
    fontFamily: Fonts.body,
    fontSize: 1.0625.rem,
    lineHeight: Unit.expression('1.65'),
    backgroundColor: Tokens.background,
    raw: {'-webkit-font-smoothing': 'antialiased', 'text-rendering': 'optimizeLegibility'},
  ),
  css('h1, h2, h3, h4').styles(
    margin: .zero,
    fontFamily: Fonts.heading,
    lineHeight: Unit.expression('1.2'),
  ),
  css('p').styles(margin: .zero),
  css('a').styles(color: Tokens.secondary),
  css('a:hover').styles(color: Tokens.primary),
  css('img').styles(maxWidth: 100.percent, height: .auto, raw: {'display': 'block'}),
  css(':focus-visible').styles(
    outline: .new(color: Tokens.secondary, style: .solid, width: OutlineWidth(3.px), offset: 3.px),
  ),
  css('::selection').styles(color: Tokens.background, backgroundColor: Tokens.primary),
  // Visually hidden but available to screen readers.
  css('.sr-only').styles(
    position: .absolute(),
    width: 1.px,
    height: 1.px,
    padding: .zero,
    margin: .all(Unit.pixels(-1)),
    overflow: .hidden,
    whiteSpace: .noWrap,
    raw: {'clip': 'rect(0, 0, 0, 0)', 'border': '0'},
  ),
  css('.skip-link').styles(
    position: .absolute(top: Unit.pixels(-100), left: 1.rem),
    zIndex: ZIndex(100),
    padding: .symmetric(horizontal: 1.rem, vertical: 0.75.rem),
    color: Tokens.background,
    fontWeight: .w700,
    backgroundColor: Tokens.secondary,
  ),
  css('.skip-link:focus').styles(raw: {'top': '1rem'}),
  css('.container').styles(
    width: 100.percent,
    maxWidth: contentWidth,
    padding: .symmetric(horizontal: 1.5.rem),
    margin: .symmetric(horizontal: .auto),
  ),
  css.media(MediaQuery.screen(maxWidth: mobileMax), [
    css('.container').styles(padding: .symmetric(horizontal: 1.rem)),
  ]),
  css.media(MediaQuery.raw('(prefers-reduced-motion: reduce)'), [
    css('html').styles(raw: {'scroll-behavior': 'auto'}),
    css('*, *::before, *::after').styles(
      raw: {
        'animation-duration': '0.01ms !important',
        'animation-iteration-count': '1 !important',
        'transition-duration': '0.01ms !important',
      },
    ),
  ]),
];

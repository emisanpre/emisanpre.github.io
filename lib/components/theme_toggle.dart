import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../constants/theme.dart';
import 'portfolio_scope.dart';

/// The site's only JavaScript: a tiny inline vanilla script placed in `<head>`
/// (no Jaspr client bundle). It:
///
/// - applies the theme before first paint (saved choice, else the system
///   `prefers-color-scheme`), so there is no flash of the wrong theme;
/// - adds `.js` to `<html>` so the theme button is only shown when it works;
/// - toggles dark/light on click of `[data-theme-toggle]`, keeps
///   `aria-pressed` in sync and persists the choice in `localStorage`;
/// - follows system theme changes while the visitor hasn't chosen one;
/// - closes the mobile menu (`<details class="nav-mobile">`) after a link is
///   tapped, on a click outside it, and on Escape.
///
/// Without JavaScript the theme follows `prefers-color-scheme` through CSS
/// (see `lib/constants/theme.dart`) and the menu still opens/closes natively.
const siteScript = r'''
(function () {
  var d = document, r = d.documentElement, key = 'theme';
  var mq = window.matchMedia ? window.matchMedia('(prefers-color-scheme: light)') : null;
  function saved() {
    try { var t = localStorage.getItem(key); return t === 'light' || t === 'dark' ? t : null; } catch (e) { return null; }
  }
  function preferred() { return saved() || (mq && mq.matches ? 'light' : 'dark'); }
  function apply(t) {
    r.setAttribute('data-theme', t);
    var b = d.querySelectorAll('[data-theme-toggle]');
    for (var i = 0; i < b.length; i++) b[i].setAttribute('aria-pressed', t === 'light' ? 'true' : 'false');
    var m = d.querySelector('meta[name="theme-color"]');
    if (m) m.setAttribute('content', t === 'light' ? '#F4F2FA' : '#090914');
  }
  r.classList.add('js');
  apply(preferred());
  if (mq && mq.addEventListener) mq.addEventListener('change', function () { if (!saved()) apply(preferred()); });
  d.addEventListener('DOMContentLoaded', function () { apply(r.getAttribute('data-theme')); });
  function closeMenu(focus) {
    var o = d.querySelector('details.nav-mobile[open]');
    if (!o) return;
    o.removeAttribute('open');
    if (focus) { var s = o.querySelector('summary'); if (s) s.focus(); }
  }
  d.addEventListener('click', function (e) {
    var t = e.target;
    if (!t || !t.closest) return;
    if (t.closest('[data-theme-toggle]')) {
      var next = r.getAttribute('data-theme') === 'light' ? 'dark' : 'light';
      apply(next);
      try { localStorage.setItem(key, next); } catch (x) {}
      return;
    }
    if (t.closest('details.nav-mobile a') || !t.closest('details.nav-mobile')) closeMenu(false);
  });
  d.addEventListener('keydown', function (e) { if (e.key === 'Escape') closeMenu(true); });
})();
''';

/// Dark/light toggle button. Static HTML; behavior comes from [siteScript].
///
/// It is a toggle button for the light theme: visible text "Light"/"Claro",
/// `aria-pressed="true"` when the light theme is on. The icon reflects the
/// current theme through CSS. Hidden until the script has run (`html.js`).
class ThemeToggle extends StatelessComponent {
  const ThemeToggle({super.key});

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    return button(
      type: ButtonType.button,
      classes: 'theme-toggle',
      attributes: {'data-theme-toggle': '', 'aria-pressed': 'false', 'title': scope.ui('toggleTheme')},
      [
        span(classes: 'theme-icon theme-icon-dark', attributes: {'aria-hidden': 'true'}, [.text('☾')]),
        span(classes: 'theme-icon theme-icon-light', attributes: {'aria-hidden': 'true'}, [.text('☀')]),
        span(classes: 'theme-text', [.text(scope.ui('themeLight'))]),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.theme-toggle').styles(
      display: .none,
      minWidth: 44.px,
      minHeight: 44.px,
      padding: .symmetric(horizontal: 0.75.rem),
      border: .all(color: Tokens.border, width: 1.px),
      cursor: .pointer,
      alignItems: .center,
      justifyContent: .center,
      gap: .all(0.4.rem),
      color: Tokens.textPrimary,
      fontFamily: Fonts.mono,
      fontSize: 0.8.rem,
      backgroundColor: Tokens.surface,
    ),
    css('.js .theme-toggle').styles(display: .inlineFlex),
    css('.theme-toggle:hover').styles(
      border: .all(color: Tokens.primary, width: 1.px),
    ),
    css('.theme-toggle[aria-pressed="true"]').styles(
      border: .all(color: Tokens.primary, width: 1.px),
    ),
    css('.theme-icon').styles(fontSize: 1.rem),
    // Icon shows the current theme.
    css('.theme-icon-light').styles(display: .none),
    css(':root[data-theme="light"] .theme-icon-light').styles(display: .inline),
    css(':root[data-theme="light"] .theme-icon-dark').styles(display: .none),
    css.media(MediaQuery.screen(maxWidth: mobileMax), [
      // Icon-only on phones; the text stays as the accessible name.
      css('.theme-text').styles(
        position: .absolute(),
        width: 1.px,
        height: 1.px,
        overflow: .hidden,
        raw: {'clip': 'rect(0, 0, 0, 0)'},
      ),
    ]),
  ];
}

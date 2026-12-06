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
/// - toggles dark/light on click of `[data-theme-toggle]` and persists the
///   choice in `localStorage` (the button label follows `data-theme` via CSS);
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
    var m = d.querySelector('meta[name="theme-color"]');
    if (m) m.setAttribute('content', t === 'light' ? '#F4F2FA' : '#090914');
  }
  r.classList.add('js');
  apply(preferred());
  if (mq && mq.addEventListener) mq.addEventListener('change', function () { if (!saved()) apply(preferred()); });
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
/// Convention (DESIGN.md §8): the button shows the **action**, i.e. the theme
/// you switch *to*: "☀ Light"/"☀ Claro" while dark is active, "☾ Dark"/
/// "☾ Oscuro" while light is active. Its accessible name is the full action
/// ("Switch to light theme" / "Cambiar a tema claro"). No `aria-pressed`: a
/// button whose label changes must not also expose a pressed state.
///
/// Both variants are pre-rendered; CSS shows the one matching
/// `<html data-theme>`, which the inline script sets before first paint and
/// on every change, so the label is always in sync with no JS text updates.
/// Hidden until the script has run (`html.js`).
class ThemeToggle extends StatelessComponent {
  const ThemeToggle({super.key});

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    Component variant(String target, String icon, String label, String action) => span(
      classes: 'theme-action theme-action-to-$target',
      [
        span(classes: 'theme-icon', attributes: {'aria-hidden': 'true'}, [.text(icon)]),
        span(classes: 'theme-label', attributes: {'aria-hidden': 'true'}, [.text(label)]),
        span(classes: 'sr-only', [.text(action)]),
      ],
    );
    return button(
      type: ButtonType.button,
      classes: 'theme-toggle',
      attributes: {'data-theme-toggle': ''},
      [
        variant('light', '☀', scope.ui('themeLight'), scope.ui('switchToLight')),
        variant('dark', '☾', scope.ui('themeDark'), scope.ui('switchToDark')),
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
      color: Tokens.textPrimary,
      fontFamily: Fonts.mono,
      fontSize: 0.8.rem,
      backgroundColor: Tokens.surface,
    ),
    css('.js .theme-toggle').styles(display: .inlineFlex),
    css('.theme-toggle:hover').styles(
      border: .all(color: Tokens.primary, width: 1.px),
    ),
    css('.theme-action').styles(display: .inlineFlex, alignItems: .center, gap: .all(0.4.rem)),
    // Dark active (default) → offer "Light"; light active → offer "Dark".
    // `display: none` also removes the inactive variant from the accessibility tree.
    css('.theme-action-to-dark').styles(display: .none),
    css(':root[data-theme="light"] .theme-action-to-light').styles(display: .none),
    css(':root[data-theme="light"] .theme-action-to-dark').styles(display: .inlineFlex),
    css('.theme-icon').styles(fontSize: 1.rem),
    css.media(MediaQuery.screen(maxWidth: mobileMax), [
      // Icon-only on phones; the full action stays as the accessible name.
      css('.theme-label').styles(display: .none),
    ]),
  ];
}

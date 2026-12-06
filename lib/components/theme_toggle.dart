import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:universal_web/web.dart' as web;

import '../constants/theme.dart';

/// Inline script placed in `<head>` that applies the saved theme before first
/// paint (avoids a dark→light flash). Kept in sync with [ThemeToggle].
const themeBootScript =
    "(function(){try{var t=localStorage.getItem('theme');"
    "if(t==='light'||t==='dark'){document.documentElement.setAttribute('data-theme',t);}}catch(e){}})();";

/// Dark/light switch. The only `@client` component on the site: everything
/// else is static HTML. Without JavaScript the site stays in the dark theme.
@client
class ThemeToggle extends StatefulComponent {
  const ThemeToggle({required this.label, required this.darkLabel, required this.lightLabel, super.key});

  /// Accessible name of the button.
  final String label;
  final String darkLabel;
  final String lightLabel;

  @override
  State<ThemeToggle> createState() => _ThemeToggleState();

  @css
  static List<StyleRule> get styles => [
    css('.theme-toggle').styles(
      display: .inlineFlex,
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
    css('.theme-toggle:hover').styles(
      border: .all(color: Tokens.primary, width: 1.px),
    ),
    css('.theme-icon').styles(fontSize: 1.rem),
    css.media(MediaQuery.screen(maxWidth: mobileMax), [
      css('.theme-text').styles(display: .none),
    ]),
  ];
}

class _ThemeToggleState extends State<ThemeToggle> {
  bool _light = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _light = web.document.documentElement?.getAttribute('data-theme') == 'light';
    }
  }

  void _toggle() {
    setState(() => _light = !_light);
    if (!kIsWeb) return;
    final theme = _light ? 'light' : 'dark';
    web.document.documentElement?.setAttribute('data-theme', theme);
    try {
      web.window.localStorage.setItem('theme', theme);
    } catch (_) {
      // Storage can be unavailable (private mode); the toggle still works.
    }
  }

  @override
  Component build(BuildContext context) {
    // Shows the theme you switch *to*, and exposes the current state.
    return button(
      type: ButtonType.button,
      classes: 'theme-toggle',
      attributes: {'aria-label': component.label, 'aria-pressed': _light ? 'true' : 'false'},
      onClick: _toggle,
      [
        span(classes: 'theme-icon', attributes: {'aria-hidden': 'true'}, [.text(_light ? '☾' : '☀')]),
        span(classes: 'theme-text', [.text(_light ? component.darkLabel : component.lightLabel)]),
      ],
    );
  }
}

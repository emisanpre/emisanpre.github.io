import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/portfolio_scope.dart';
import '../components/ui.dart';
import '../constants/theme.dart';

class AboutSection extends StatelessComponent {
  const AboutSection({required this.index, super.key});

  final int index;

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final about = scope.portfolio.about;
    return SectionFrame(
      id: 'about',
      index: index,
      title: about.title == null ? 'About' : scope.t(about.title!),
      child: div(classes: about.avatar == null ? 'about-grid' : 'about-grid has-avatar', [
        if (about.avatar != null) div(classes: 'about-avatar', [portfolioImage(about.avatar!, scope)]),
        div(classes: 'about-bio', [
          if (about.biography != null) ...paragraphs(scope.t(about.biography!)),
        ]),
        if (about.facts.isNotEmpty)
          dl(classes: 'facts', [
            for (final fact in about.facts)
              div(classes: 'fact', [
                dt([.text(scope.t(fact.label))]),
                dd([.text(scope.t(fact.value))]),
              ]),
          ]),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.about-grid').styles(
      display: .grid,
      alignItems: .start,
      gap: .all(2.5.rem),
      raw: {'grid-template-columns': 'minmax(0, 1.6fr) minmax(0, 1fr)'},
    ),
    css('.about-grid.has-avatar').styles(raw: {'grid-template-columns': '10rem minmax(0, 1.6fr) minmax(0, 1fr)'}),
    css('.about-avatar img').styles(
      width: 10.rem,
      height: 10.rem,
      border: .all(color: Tokens.primary, width: 2.px),
      raw: {'object-fit': 'cover', 'box-shadow': '4px 4px 0 var(--secondary)'},
    ),
    css('.about-bio').styles(
      display: .flex,
      maxWidth: 42.rem,
      flexDirection: .column,
      gap: .all(1.rem),
      color: Tokens.textSecondary,
      fontSize: 1.1.rem,
    ),
    css('.facts').styles(display: .grid, margin: .zero, gap: .all(0.75.rem)),
    css('.fact').styles(
      padding: .symmetric(horizontal: 1.rem, vertical: 0.75.rem),
      border: .only(
        left: BorderSide(color: Tokens.primary, width: 3.px),
      ),
      backgroundColor: Tokens.surface,
    ),
    css('.fact dt').styles(
      color: Tokens.textSecondary,
      fontFamily: Fonts.mono,
      fontSize: 0.75.rem,
      textTransform: .upperCase,
      letterSpacing: 0.06.em,
    ),
    css('.fact dd').styles(margin: .zero, fontWeight: .w600),
    css.media(MediaQuery.screen(maxWidth: tabletMax), [
      css('.about-grid, .about-grid.has-avatar').styles(raw: {'grid-template-columns': 'minmax(0, 1fr)'}),
    ]),
  ];
}

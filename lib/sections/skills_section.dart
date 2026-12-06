import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/portfolio_scope.dart';
import '../components/ui.dart';
import '../constants/theme.dart';

class SkillsSection extends StatelessComponent {
  const SkillsSection({required this.index, super.key});

  final int index;

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final skills = scope.portfolio.skills;
    return SectionFrame(
      id: 'skills',
      index: index,
      title: skills.title == null ? 'Skills' : scope.t(skills.title!),
      child: div(classes: 'skill-groups', [
        for (final group in skills.groups)
          article(
            classes: 'panel skill-group',
            attributes: {'aria-labelledby': 'skill-${group.id}'},
            [
              h3(id: 'skill-${group.id}', classes: 'skill-group-title', [.text(scope.t(group.title))]),
              ul(classes: 'skill-list', [
                for (final skill in group.skills)
                  li(classes: 'skill', [
                    span(classes: 'skill-node', attributes: {'aria-hidden': 'true'}, []),
                    span([.text(skill.name)]),
                    if (skill.level != null) span(classes: 'skill-level', [.text(scope.t(skill.level!))]),
                  ]),
              ]),
            ],
          ),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.panel').styles(
      position: .relative(),
      padding: .all(1.5.rem),
      border: .all(color: Tokens.border, width: 1.px),
      backgroundColor: Tokens.surface,
      raw: {'transition': 'border-color 0.2s ease, box-shadow 0.2s ease, transform 0.2s ease'},
    ),
    // Pixel corner accents.
    css('.panel::before, .panel::after').styles(
      content: '""',
      position: .absolute(),
      width: 8.px,
      height: 8.px,
      backgroundColor: Tokens.primary,
    ),
    css('.panel::before').styles(raw: {'top': '-1px', 'left': '-1px'}),
    css('.panel::after').styles(raw: {'right': '-1px', 'bottom': '-1px'}),
    css('.panel:hover').styles(
      border: .all(color: Tokens.primary, width: 1.px),
      raw: {'box-shadow': '0 0 24px var(--glow)'},
    ),
    css('.skill-groups').styles(
      display: .grid,
      gap: .all(1.25.rem),
      raw: {'grid-template-columns': 'repeat(auto-fit, minmax(15rem, 1fr))'},
    ),
    css('.skill-group-title').styles(
      margin: .only(bottom: 1.rem),
      color: Tokens.secondary,
      fontFamily: Fonts.mono,
      fontSize: 0.95.rem,
      textTransform: .upperCase,
      letterSpacing: 0.05.em,
    ),
    css('.skill-list').styles(
      display: .flex,
      padding: .zero,
      margin: .zero,
      listStyle: .none,
      flexDirection: .column,
      gap: .all(0.5.rem),
    ),
    css('.skill').styles(display: .flex, alignItems: .center, gap: .all(0.6.rem), fontWeight: .w500),
    css('.skill-node').styles(
      width: 0.6.rem,
      height: 0.6.rem,
      border: .all(color: Tokens.primary, width: 2.px),
      flex: Flex(shrink: 0),
    ),
    css('.skill-level').styles(
      margin: .only(left: .auto),
      color: Tokens.textSecondary,
      fontFamily: Fonts.mono,
      fontSize: 0.75.rem,
    ),
  ];
}

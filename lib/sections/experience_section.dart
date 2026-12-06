import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/portfolio_scope.dart';
import '../components/ui.dart';
import '../constants/theme.dart';
import '../models/dates.dart';

/// Timeline in JSON order (keep newest first in the file).
class ExperienceSection extends StatelessComponent {
  const ExperienceSection({required this.index, super.key});

  final int index;

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final experience = scope.portfolio.experience;
    final present = scope.ui('present');

    return SectionFrame(
      id: 'experience',
      index: index,
      title: experience.title == null ? 'Experience' : scope.t(experience.title!),
      child: experience.items.isEmpty
          ? p(classes: 'empty-message', [.text(scope.t(experience.emptyMessage!))])
          : ol(classes: 'timeline', [
              for (final item in experience.items)
                li(classes: 'timeline-item', key: ValueKey(item.id), [
                  span(classes: 'timeline-marker', attributes: {'aria-hidden': 'true'}, []),
                  article(classes: 'panel timeline-card', [
                    itemMeta([
                      formatRange(
                        item.startDate,
                        item.endDate,
                        current: item.current,
                        presentLabel: present,
                        locale: scope.locale,
                      ),
                      if (item.type != null) scope.t(item.type!),
                      if (item.location != null) scope.t(item.location!),
                    ]),
                    h3(classes: 'timeline-role', [.text(scope.t(item.role))]),
                    p(classes: 'timeline-org', [
                      if (item.url != null)
                        SmartLink(href: item.url!, children: [.text(item.organization)])
                      else
                        .text(item.organization),
                    ]),
                    if (item.description != null) ...paragraphs(scope.t(item.description!), classes: 'timeline-text'),
                    if (item.achievements.isNotEmpty)
                      ul(classes: 'timeline-achievements', [
                        for (final a in item.achievements) li([.text(scope.t(a))]),
                      ]),
                    TagList(item.technologies, label: scope.ui('technologies')),
                  ]),
                ]),
            ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.timeline').styles(
      display: .flex,
      position: .relative(),
      padding: .only(left: 2.rem),
      margin: .zero,
      listStyle: .none,
      flexDirection: .column,
      gap: .all(1.5.rem),
    ),
    css('.timeline::before').styles(
      content: '""',
      position: .absolute(top: .zero, bottom: .zero, left: 0.45.rem),
      width: 2.px,
      raw: {'background': 'linear-gradient(var(--primary), var(--secondary))'},
    ),
    css('.timeline-item').styles(position: .relative()),
    css('.timeline-marker').styles(
      position: .absolute(top: 1.6.rem, left: Unit.expression('-2rem')),
      width: 1.rem,
      height: 1.rem,
      border: .all(color: Tokens.primary, width: 3.px),
      backgroundColor: Tokens.background,
    ),
    css('.timeline-card').styles(display: .flex, flexDirection: .column, gap: .all(0.6.rem)),
    css('.timeline-role').styles(fontSize: 1.25.rem),
    css('.timeline-org').styles(color: Tokens.primary, fontWeight: .w600),
    css('.timeline-text, .timeline-achievements').styles(color: Tokens.textSecondary, fontSize: 0.95.rem),
    css('.timeline-achievements').styles(
      padding: .only(left: 1.2.rem),
      margin: .zero,
    ),
    css('.item-meta').styles(
      display: .flex,
      padding: .zero,
      margin: .zero,
      listStyle: .none,
      flexWrap: .wrap,
      gap: .all(0.75.rem),
      color: Tokens.textSecondary,
      fontFamily: Fonts.mono,
      fontSize: 0.8.rem,
    ),
    css('.item-meta li + li::before').styles(content: '"· "', color: Tokens.border),
    css('.empty-message').styles(color: Tokens.textSecondary, fontFamily: Fonts.mono),
  ];
}

/// Mono metadata row (dates · type · location). Null/empty parts are skipped.
/// Also used by the education section.
Component itemMeta(List<String?> parts) {
  final items = [
    for (final part in parts)
      if (part != null && part.isNotEmpty) part,
  ];
  if (items.isEmpty) return const Component.empty();
  return ul(classes: 'item-meta', [
    for (final item in items) li([.text(item)]),
  ]);
}

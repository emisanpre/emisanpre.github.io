import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/portfolio_scope.dart';
import '../components/ui.dart';
import '../constants/theme.dart';
import '../models/dates.dart';
import 'experience_section.dart' show itemMeta;

class EducationSection extends StatelessComponent {
  const EducationSection({required this.index, super.key});

  final int index;

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final education = scope.portfolio.education;
    return SectionFrame(
      id: 'education',
      index: index,
      title: education.title == null ? 'Education' : scope.t(education.title!),
      child: div(classes: 'education-grid', [
        for (final item in education.items)
          article(classes: 'panel education-card', key: ValueKey(item.id), [
            itemMeta([
              formatRange(
                item.startDate,
                item.endDate,
                current: false,
                presentLabel: scope.ui('present'),
                locale: scope.locale,
              ),
            ]),
            h3(classes: 'education-title', [.text(scope.t(item.qualification))]),
            p(classes: 'education-institution', [.text(item.institution)]),
            if (item.description != null) ...paragraphs(scope.t(item.description!), classes: 'education-text'),
            if (item.credentialUrl != null)
              SmartLink(href: item.credentialUrl!, classes: 'project-link', children: [.text(scope.ui('credential'))]),
          ]),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.education-grid').styles(
      display: .grid,
      gap: .all(1.25.rem),
      raw: {'grid-template-columns': 'repeat(auto-fill, minmax(min(100%, 18rem), 1fr))'},
    ),
    css('.education-card').styles(display: .flex, flexDirection: .column, gap: .all(0.5.rem)),
    css('.education-title').styles(fontSize: 1.15.rem),
    css('.education-institution').styles(color: Tokens.primary, fontWeight: .w600),
    css('.education-text').styles(color: Tokens.textSecondary, fontSize: 0.95.rem),
  ];
}

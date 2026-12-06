import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/portfolio_scope.dart';
import '../components/ui.dart';
import '../constants/theme.dart';
import '../models/portfolio.dart';

class ProjectsSection extends StatelessComponent {
  const ProjectsSection({required this.index, super.key});

  final int index;

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final projects = scope.portfolio.projects;
    return SectionFrame(
      id: 'projects',
      index: index,
      title: projects.title == null ? 'Projects' : scope.t(projects.title!),
      child: div(classes: 'project-grid', [
        for (final project in projects.items) ProjectCard(project: project, key: ValueKey(project.id)),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.project-grid').styles(
      display: .grid,
      gap: .all(1.5.rem),
      raw: {'grid-template-columns': 'repeat(auto-fill, minmax(min(100%, 20rem), 1fr))'},
    ),
  ];
}

/// One project, styled as a "mission card" but written like a case study.
class ProjectCard extends StatelessComponent {
  const ProjectCard({required this.project, super.key});

  final Project project;

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final titleId = 'project-${project.id}';
    final meta = [
      if (project.category != null) scope.t(project.category!),
      if (project.period != null) scope.t(project.period!),
      if (project.status != null) scope.t(project.status!),
    ];

    return article(
      id: project.id,
      classes: project.featured ? 'panel project featured' : 'panel project',
      attributes: {'aria-labelledby': titleId},
      [
        if (project.image != null) div(classes: 'project-image', [portfolioImage(project.image!, scope)]),
        div(classes: 'project-body', [
          if (project.featured || meta.isNotEmpty)
            p(classes: 'project-meta', [
              if (project.featured) span(classes: 'project-featured', [.text('★ ${scope.ui('featured')}')]),
              if (meta.isNotEmpty) span([.text(meta.join(' · '))]),
            ]),
          h3(id: titleId, classes: 'project-title', [.text(scope.t(project.title))]),
          p(classes: 'project-summary', [.text(scope.t(project.summary))]),
          if (project.description != null) ...paragraphs(scope.t(project.description!), classes: 'project-description'),
          if (project.role != null)
            p(classes: 'project-role', [
              span(classes: 'project-label', [.text('${scope.ui('role')}: ')]),
              .text(scope.t(project.role!)),
            ]),
          if (project.highlights.isNotEmpty) ...[
            p(classes: 'project-label', [.text(scope.ui('highlights'))]),
            ul(classes: 'project-highlights', [
              for (final h in project.highlights) li([.text(scope.t(h))]),
            ]),
          ],
          TagList(project.technologies, label: scope.ui('technologies')),
          if (project.demoUrl != null || project.repositoryUrl != null)
            div(classes: 'project-links', [
              if (project.demoUrl != null)
                SmartLink(href: project.demoUrl!, classes: 'project-link', children: [.text(scope.ui('liveDemo'))]),
              if (project.repositoryUrl != null)
                SmartLink(
                  href: project.repositoryUrl!,
                  classes: 'project-link',
                  children: [.text(scope.ui('sourceCode'))],
                ),
            ]),
        ]),
      ],
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.project').styles(
      display: .flex,
      padding: .zero,
      flexDirection: .column,
    ),
    css('.project:hover').styles(transform: .translate(y: Unit.pixels(-3))),
    css('.project.featured').styles(
      border: .all(color: Tokens.primary, width: 1.px),
    ),
    css('.project-image').styles(
      overflow: .hidden,
      border: .only(
        bottom: BorderSide(color: Tokens.border, width: 1.px),
      ),
      aspectRatio: AspectRatio(16, 9),
      backgroundColor: Tokens.surfaceElevated,
    ),
    css('.project-image img').styles(width: 100.percent, height: 100.percent, raw: {'object-fit': 'cover'}),
    css('.project-body').styles(
      display: .flex,
      padding: .all(1.5.rem),
      flexDirection: .column,
      flex: Flex(grow: 1),
      gap: .all(0.85.rem),
    ),
    css('.project-meta').styles(
      display: .flex,
      flexWrap: .wrap,
      gap: .all(0.75.rem),
      color: Tokens.textSecondary,
      fontFamily: Fonts.mono,
      fontSize: 0.75.rem,
      textTransform: .upperCase,
      letterSpacing: 0.05.em,
    ),
    css('.project-featured').styles(color: Tokens.highlight),
    css('.project-title').styles(fontSize: 1.35.rem),
    css('.project-summary').styles(color: Tokens.textPrimary),
    css('.project-description, .project-role, .project-highlights').styles(
      color: Tokens.textSecondary,
      fontSize: 0.95.rem,
    ),
    css('.project-label').styles(
      color: Tokens.secondary,
      fontFamily: Fonts.mono,
      fontSize: 0.8.rem,
      textTransform: .upperCase,
    ),
    css('.project-highlights').styles(
      padding: .only(left: 1.2.rem),
      margin: .zero,
    ),
    css('.project-links').styles(
      display: .flex,
      margin: .only(top: .auto),
      padding: .only(top: 0.5.rem),
      flexWrap: .wrap,
      gap: .all(1.rem),
    ),
    css('.project-link').styles(
      display: .inlineFlex,
      minHeight: 44.px,
      alignItems: .center,
      fontFamily: Fonts.mono,
      fontSize: 0.85.rem,
      fontWeight: .w700,
    ),
  ];
}

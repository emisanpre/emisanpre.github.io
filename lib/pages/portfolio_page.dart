import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/portfolio_scope.dart';
import '../components/site_footer.dart';
import '../components/site_header.dart';
import '../components/theme_toggle.dart';
import '../models/portfolio.dart';
import '../sections/about_section.dart';
import '../sections/contact_section.dart';
import '../sections/education_section.dart';
import '../sections/experience_section.dart';
import '../sections/hero_section.dart';
import '../sections/projects_section.dart';
import '../sections/skills_section.dart';

/// The one-page portfolio in a given [locale]. Pre-rendered once per locale.
class PortfolioPage extends StatelessComponent {
  const PortfolioPage({required this.portfolio, required this.locale, super.key});

  final Portfolio portfolio;
  final String locale;

  @override
  Component build(BuildContext context) {
    final site = portfolio.site;
    final title = site.seoTitle.resolve(locale);
    final description = site.seoDescription.resolve(locale);
    final canonical = '${site.url}${site.pathFor(locale)}';
    final ogImage = site.ogImage == null ? null : site.absoluteUrl(site.ogImage!);
    final ogImageAlt = site.ogImageAlt?.resolve(locale);

    // Sections render in this fixed order; each hides itself when disabled
    // or empty, and the decorative numbering follows what is visible.
    final visible = portfolio.visibleSectionIds;
    var index = 0;
    final sections = <Component>[
      if (visible.contains('about')) AboutSection(index: ++index),
      if (visible.contains('skills')) SkillsSection(index: ++index),
      if (visible.contains('projects')) ProjectsSection(index: ++index),
      if (visible.contains('experience')) ExperienceSection(index: ++index),
      if (visible.contains('education')) EducationSection(index: ++index),
      if (visible.contains('contact')) ContactSection(index: ++index),
    ];

    return PortfolioScope(
      portfolio: portfolio,
      locale: locale,
      child: .fragment([
        Document.html(attributes: {'lang': locale}),
        Document.head(
          title: title,
          meta: {
            'description': description,
            'theme-color': '#090914',
            'twitter:card': ogImage == null ? 'summary' : 'summary_large_image',
            'twitter:title': title,
            'twitter:description': description,
            'twitter:image': ?ogImage,
            'twitter:image:alt': ?(ogImage == null ? null : ogImageAlt),
          },
          children: [
            script(content: siteScript),
            link(rel: 'canonical', href: canonical),
            for (final l in site.locales)
              link(rel: 'alternate', href: '${site.url}${site.pathFor(l)}', attributes: {'hreflang': l}),
            link(
              rel: 'alternate',
              href: '${site.url}${site.pathFor(site.defaultLocale)}',
              attributes: {'hreflang': 'x-default'},
            ),
            meta(attributes: {'property': 'og:type', 'content': 'website'}),
            meta(attributes: {'property': 'og:title', 'content': title}),
            meta(attributes: {'property': 'og:description', 'content': description}),
            meta(attributes: {'property': 'og:url', 'content': canonical}),
            meta(attributes: {'property': 'og:site_name', 'content': site.brand}),
            meta(attributes: {'property': 'og:locale', 'content': locale}),
            if (ogImage != null) ...[
              meta(attributes: {'property': 'og:image', 'content': ogImage}),
              if (ogImageAlt != null) meta(attributes: {'property': 'og:image:alt', 'content': ogImageAlt}),
            ],
            link(rel: 'icon', href: '/favicon.ico'),
            link(rel: 'preconnect', href: 'https://fonts.googleapis.com'),
            link(rel: 'preconnect', href: 'https://fonts.gstatic.com', attributes: {'crossorigin': ''}),
            link(
              rel: 'stylesheet',
              href:
                  'https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@400;700'
                  '&family=Press+Start+2P&family=Space+Grotesk:wght@400;500;600;700&display=swap',
            ),
          ],
        ),
        a(href: '#main', classes: 'skip-link', [.text(portfolio.ui.get('skipToContent', locale))]),
        div(id: 'top', [
          const SiteHeader(),
          main_(id: 'main', [const HeroSection(), ...sections]),
          const SiteFooter(),
        ]),
      ]),
    );
  }
}

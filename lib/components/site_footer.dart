import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../constants/theme.dart';
import 'portfolio_scope.dart';
import 'ui.dart';

class SiteFooter extends StatelessComponent {
  const SiteFooter({super.key});

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final portfolio = scope.portfolio;
    final footerData = portfolio.footer;
    final name = footerData.copyrightName ?? portfolio.hero.name;
    // Year of the build; the site is rebuilt on every deploy.
    final year = DateTime.now().year;

    return footer(classes: 'site-footer', [
      div(classes: 'container footer-inner', [
        p([.text('© $year $name')]),
        if (footerData.showSocials && portfolio.contact.socials.isNotEmpty)
          ul(classes: 'footer-socials', [
            for (final social in portfolio.contact.socials)
              li([
                SmartLink(href: social.url, children: [.text(social.label)]),
              ]),
          ]),
        if (footerData.note != null)
          p(classes: 'footer-note', [
            span(classes: 'status-dot', attributes: {'aria-hidden': 'true'}, []),
            .text(scope.t(footerData.note!)),
          ]),
        a(href: '#top', classes: 'footer-top', [.text('↑ ${scope.ui('backToTop')}')]),
      ]),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.site-footer').styles(
      padding: .symmetric(vertical: 2.rem),
      border: .only(
        top: BorderSide(color: Tokens.border, width: 1.px),
      ),
      color: Tokens.textSecondary,
      fontFamily: Fonts.mono,
      fontSize: 0.8.rem,
    ),
    css('.footer-inner').styles(
      display: .flex,
      flexWrap: .wrap,
      alignItems: .center,
      justifyContent: .spaceBetween,
      gap: .all(1.rem),
    ),
    css('.footer-socials').styles(display: .flex, padding: .zero, margin: .zero, listStyle: .none, gap: .all(1.rem)),
    css('.footer-note').styles(display: .flex, alignItems: .center, gap: .all(0.5.rem)),
    css('.footer-top').styles(display: .inlineFlex, minHeight: 44.px, alignItems: .center),
  ];
}

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/portfolio_scope.dart';
import '../components/ui.dart';
import '../constants/theme.dart';

/// Contact: invitation, email button and social links. No form (DESIGN.md §3.8).
class ContactSection extends StatelessComponent {
  const ContactSection({required this.index, super.key});

  final int index;

  @override
  Component build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final contact = scope.portfolio.contact;
    return SectionFrame(
      id: 'contact',
      index: index,
      title: contact.title == null ? 'Contact' : scope.t(contact.title!),
      child: div(classes: 'panel contact-panel', [
        if (contact.description != null) p(classes: 'contact-text', [.text(scope.t(contact.description!))]),
        div(classes: 'contact-actions', [
          if (contact.email != null) ButtonLink(href: 'mailto:${contact.email}', text: contact.email!),
          for (final social in contact.socials) ButtonLink(href: social.url, text: social.label, primary: false),
        ]),
      ]),
    );
  }

  @css
  static List<StyleRule> get styles => [
    css('.contact-panel').styles(
      display: .flex,
      padding: .all(2.5.rem),
      flexDirection: .column,
      alignItems: .start,
      gap: .all(1.5.rem),
    ),
    css('.contact-text').styles(maxWidth: 40.rem, color: Tokens.textSecondary, fontSize: 1.15.rem),
    css('.contact-actions').styles(display: .flex, flexWrap: .wrap, gap: .all(0.75.rem)),
    css('.contact-actions .btn').styles(textTransform: .none),
    css.media(MediaQuery.screen(maxWidth: mobileMax), [
      css('.contact-panel').styles(padding: .all(1.5.rem)),
      css('.contact-actions .btn').styles(raw: {'overflow-wrap': 'anywhere'}),
    ]),
  ];
}

import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'data/portfolio_loader.dart';
import 'pages/portfolio_page.dart';

/// Root component (server-only: it reads `content/portfolio.json`).
///
/// One pre-rendered route per locale: the default locale at `/` and every
/// other locale at `/<code>` (e.g. `/es`). All routes render the same
/// one-page portfolio from the same JSON.
class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    // Read on each render so `jaspr serve` picks up JSON edits on refresh.
    final portfolio = loadPortfolio();
    final site = portfolio.site;
    return Router(
      routes: [
        for (final locale in site.locales)
          Route(
            path: site.routeFor(locale),
            title: site.seoTitle.resolve(locale),
            builder: (context, state) => PortfolioPage(portfolio: portfolio, locale: locale),
          ),
      ],
    );
  }
}

import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'pages/home.dart';

/// Root component of the portfolio.
///
/// With multi-page routing every route is pre-rendered to its own HTML file
/// during `jaspr build`. Add new pages by adding a [Route] here.
class App extends StatelessComponent {
  const App({super.key});

  @override
  Component build(BuildContext context) {
    return div(classes: 'main', [
      Router(
        routes: [
          Route(
            path: '/',
            title: 'Emilio Santillana | Portafolio',
            builder: (context, state) => const Home(),
          ),
        ],
      ),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.main', [
      css('&').styles(
        display: .flex,
        minHeight: 100.vh,
        flexDirection: .column,
      ),
      css('section').styles(
        display: .flex,
        flexDirection: .column,
        justifyContent: .center,
        alignItems: .center,
        flex: Flex(grow: 1),
        padding: .all(2.rem),
        textAlign: .center,
      ),
    ]),
  ];
}

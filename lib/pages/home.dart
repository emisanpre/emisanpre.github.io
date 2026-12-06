import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// Placeholder home page. The full portfolio design comes later.
class Home extends StatelessComponent {
  const Home({super.key});

  @override
  Component build(BuildContext context) {
    return const section([
      h1([.text('Emilio Santillana')]),
      p([.text('Portafolio en construcción.')]),
    ]);
  }
}

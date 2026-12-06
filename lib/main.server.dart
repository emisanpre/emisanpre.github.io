/// The entrypoint for the **server** environment.
///
/// The [main] method will only be executed on the server during pre-rendering.
/// To run code on the client, check the `main.client.dart` file.
library;

// Server-specific Jaspr import.
import 'package:jaspr/server.dart';

// Imports the [App] component.
import 'app.dart';

// This file is generated automatically by Jaspr, do not remove or edit.
import 'main.server.options.dart';

void main() {
  // Initializes the server environment with the generated default options.
  Jaspr.initializeApp(
    options: defaultServerOptions,
  );

  // [Document] renders <html>, <head> and <body>. Title, `lang`, description
  // and Open Graph tags are set per page from content/portfolio.json
  // (see lib/pages/portfolio_page.dart). Global styles: lib/constants/theme.dart.
  runApp(
    Document(
      viewport: 'width=device-width, initial-scale=1',
      body: const App(),
    ),
  );
}

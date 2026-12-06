// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/client.dart';

import 'package:portfolio/components/theme_toggle.dart'
    deferred as _theme_toggle;

/// Default [ClientOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.client.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultClientOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ClientOptions get defaultClientOptions => ClientOptions(
  clients: {
    'theme_toggle': ClientLoader(
      (p) => _theme_toggle.ThemeToggle(
        label: p.get<String>('label'),
        darkLabel: p.get<String>('darkLabel'),
        lightLabel: p.get<String>('lightLabel'),
      ),
      loader: _theme_toggle.loadLibrary,
    ),
  },
);

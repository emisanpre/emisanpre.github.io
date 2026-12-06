import 'package:jaspr/dom.dart';

/// Shared colors for the site.
const primaryColor = Color('#01589B');

/// Global CSS styles, rendered automatically through the @css annotation.
@css
List<StyleRule> get styles => [
  css.import('https://fonts.googleapis.com/css?family=Roboto'),
  css('html, body').styles(
    width: 100.percent,
    minHeight: 100.vh,
    padding: .zero,
    margin: .zero,
    fontFamily: const .list([FontFamily('Roboto'), FontFamilies.sansSerif]),
  ),
  css('h1').styles(
    margin: .unset,
    fontSize: 3.rem,
    color: primaryColor,
  ),
];

/// Server/build-only loader for `content/portfolio.json`.
///
/// Uses `dart:io`, so it must only be imported from server-side code (the
/// pre-rendered page components), never from a `@client` component.
library;

import 'dart:convert';
import 'dart:io';

import '../models/portfolio.dart';

/// Path of the content file, relative to the project root (the working
/// directory of `jaspr serve` and `jaspr build`).
const portfolioJsonPath = 'content/portfolio.json';

/// Reads and parses the portfolio content.
///
/// Read on every render, so during `jaspr serve` a browser refresh picks up
/// JSON edits without restarting. A malformed file throws, which fails
/// `jaspr build` (and therefore CI) instead of publishing a broken site.
Portfolio loadPortfolio({String path = portfolioJsonPath}) {
  final file = File(path);
  if (!file.existsSync()) {
    throw StateError('Portfolio content not found at "${file.absolute.path}".');
  }
  final Object? json;
  try {
    json = jsonDecode(file.readAsStringSync());
  } on FormatException catch (e) {
    throw FormatException('$path is not valid JSON: ${e.message}', e.source, e.offset);
  }
  return Portfolio.fromJson(json);
}

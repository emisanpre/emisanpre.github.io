// dart format off
// ignore_for_file: type=lint

// GENERATED FILE, DO NOT MODIFY
// Generated with jaspr_builder

import 'package:jaspr/server.dart';
import 'package:portfolio/components/site_footer.dart' as _site_footer;
import 'package:portfolio/components/site_header.dart' as _site_header;
import 'package:portfolio/components/theme_toggle.dart' as _theme_toggle;
import 'package:portfolio/components/ui.dart' as _ui;
import 'package:portfolio/constants/theme.dart' as _theme;
import 'package:portfolio/sections/about_section.dart' as _about_section;
import 'package:portfolio/sections/contact_section.dart' as _contact_section;
import 'package:portfolio/sections/education_section.dart'
    as _education_section;
import 'package:portfolio/sections/experience_section.dart'
    as _experience_section;
import 'package:portfolio/sections/hero_section.dart' as _hero_section;
import 'package:portfolio/sections/projects_section.dart' as _projects_section;
import 'package:portfolio/sections/skills_section.dart' as _skills_section;

/// Default [ServerOptions] for use with your Jaspr project.
///
/// Use this to initialize Jaspr **before** calling [runApp].
///
/// Example:
/// ```dart
/// import 'main.server.options.dart';
///
/// void main() {
///   Jaspr.initializeApp(
///     options: defaultServerOptions,
///   );
///
///   runApp(...);
/// }
/// ```
ServerOptions get defaultServerOptions => ServerOptions(
  clientId: 'main.client.dart.js',
  clients: {
    _theme_toggle.ThemeToggle: ClientTarget<_theme_toggle.ThemeToggle>(
      'theme_toggle',
      params: __theme_toggleThemeToggle,
    ),
  },
  styles: () => [
    ..._theme.styles,
    ..._site_footer.SiteFooter.styles,
    ..._site_header.LanguageSwitch.styles,
    ..._site_header.SiteHeader.styles,
    ..._theme_toggle.ThemeToggle.styles,
    ..._ui.ButtonLink.styles,
    ..._ui.SectionFrame.styles,
    ..._ui.TagList.styles,
    ..._about_section.AboutSection.styles,
    ..._contact_section.ContactSection.styles,
    ..._education_section.EducationSection.styles,
    ..._experience_section.ExperienceSection.styles,
    ..._hero_section.HeroSection.styles,
    ..._projects_section.ProjectCard.styles,
    ..._projects_section.ProjectsSection.styles,
    ..._skills_section.SkillsSection.styles,
  ],
);

Map<String, Object?> __theme_toggleThemeToggle(_theme_toggle.ThemeToggle c) => {
  'label': c.label,
  'darkLabel': c.darkLabel,
  'lightLabel': c.lightLabel,
};

/// Typed model of `content/portfolio.json`.
///
/// Pure Dart (no `dart:io`, no Jaspr): parsing lives here, file loading lives in
/// `lib/data/portfolio_loader.dart`, rendering lives in `lib/sections/`.
library;

import 'json_reader.dart';
import 'localized_text.dart';

export 'json_reader.dart' show PortfolioFormatException;
export 'localized_text.dart';

/// Root of the portfolio document.
class Portfolio {
  const Portfolio({
    required this.site,
    required this.ui,
    required this.navigation,
    required this.hero,
    required this.about,
    required this.skills,
    required this.projects,
    required this.experience,
    required this.education,
    required this.contact,
    required this.footer,
  });

  factory Portfolio.fromJson(Object? json) {
    final r = JsonReader.of(json, '');
    return Portfolio(
      site: SiteConfig.fromJson(r.object('site')),
      ui: UiStrings.fromJson(r.optionalObject('ui')),
      navigation: r.objects('navigation', NavItem.fromJson).where((n) => n.enabled).toList(),
      hero: HeroContent.fromJson(r.object('hero')),
      about: AboutContent.fromJson(r.optionalObject('about')),
      skills: SkillsContent.fromJson(r.optionalObject('skills')),
      projects: ProjectsContent.fromJson(r.optionalObject('projects')),
      experience: ExperienceContent.fromJson(r.optionalObject('experience')),
      education: EducationContent.fromJson(r.optionalObject('education')),
      contact: ContactContent.fromJson(r.optionalObject('contact')),
      footer: Footer.fromJson(r.optionalObject('footer')),
    );
  }

  final SiteConfig site;
  final UiStrings ui;
  final List<NavItem> navigation;
  final HeroContent hero;
  final AboutContent about;
  final SkillsContent skills;
  final ProjectsContent projects;
  final ExperienceContent experience;
  final EducationContent education;
  final ContactContent contact;
  final Footer footer;

  /// IDs of the sections that will actually render (enabled and non-empty).
  Set<String> get visibleSectionIds => {
    if (about.isVisible) 'about',
    if (skills.isVisible) 'skills',
    if (projects.isVisible) 'projects',
    if (experience.isVisible) 'experience',
    if (education.isVisible) 'education',
    if (contact.isVisible) 'contact',
  };

  /// Navigation entries whose target section is visible.
  List<NavItem> get visibleNavigation => [
    for (final item in navigation)
      if (visibleSectionIds.contains(item.id)) item,
  ];
}

// ---------------------------------------------------------------------------
// Site, UI strings, navigation
// ---------------------------------------------------------------------------

class SiteConfig {
  const SiteConfig({
    required this.brand,
    required this.url,
    required this.defaultLocale,
    required this.locales,
    required this.tagline,
    required this.seoTitle,
    required this.seoDescription,
    this.ogImage,
    this.ogImageAlt,
  });

  factory SiteConfig.fromJson(JsonReader r) {
    final defaultLocale = r.optionalString('defaultLocale') ?? LocalizedText.fallbackLocale;
    final locales = r.strings('locales');
    final seo = r.object('seo');
    return SiteConfig(
      brand: r.string('brand'),
      url: _stripTrailingSlash(r.string('url')),
      defaultLocale: defaultLocale,
      locales: [defaultLocale, ...locales.where((l) => l != defaultLocale)],
      tagline: r.optionalText('tagline'),
      seoTitle: seo.text('title'),
      seoDescription: seo.text('description'),
      ogImage: safeUrl(seo.optionalString('ogImage')),
      ogImageAlt: seo.optionalText('ogImageAlt'),
    );
  }

  final String brand;

  /// Absolute site URL without trailing slash, used for canonical/og links.
  final String url;

  /// Language served at `/`. Other locales are served at `/<code>/`.
  final String defaultLocale;

  /// All locales, default first.
  final List<String> locales;
  final LocalizedText? tagline;
  final LocalizedText seoTitle;
  final LocalizedText seoDescription;

  /// Social preview image (1200×630 recommended). Root-relative paths are
  /// made absolute with [url] in the meta tags.
  final String? ogImage;
  final LocalizedText? ogImageAlt;

  /// Absolute URL for [path] (`/x` → `https://site/x`); absolute URLs as-is.
  String absoluteUrl(String path) => path.startsWith('/') ? '$url$path' : path;

  /// Route path for [locale]: `/` for the default, `/<code>` for others.
  String routeFor(String locale) => locale == defaultLocale ? '/' : '/$locale';

  /// Public link for [locale]. Non-default locales are pre-rendered to
  /// `<code>/index.html`, so they are linked with a trailing slash (`/es/`)
  /// to avoid a redirect on GitHub Pages.
  String pathFor(String locale) => locale == defaultLocale ? '/' : '/$locale/';
}

/// Interface copy (buttons, labels, accessibility text). Every key has a
/// built-in English/Spanish default, so `ui` can be omitted or partial in JSON.
class UiStrings {
  const UiStrings(this._values);

  factory UiStrings.fromJson(JsonReader? r) {
    final values = {...defaults};
    if (r != null) {
      for (final key in r.json.keys) {
        final text = r.optionalText(key);
        if (text != null) values[key] = text;
      }
    }
    return UiStrings(values);
  }

  static final Map<String, LocalizedText> defaults = {
    'skipToContent': const LocalizedText({'en': 'Skip to content', 'es': 'Saltar al contenido'}),
    'menu': const LocalizedText({'en': 'Menu', 'es': 'Menú'}),
    'mainNavigation': const LocalizedText({'en': 'Main navigation', 'es': 'Navegación principal'}),
    'themeLight': const LocalizedText({'en': 'Light', 'es': 'Claro'}),
    'themeDark': const LocalizedText({'en': 'Dark', 'es': 'Oscuro'}),
    'switchToLight': const LocalizedText({'en': 'Switch to light theme', 'es': 'Cambiar a tema claro'}),
    'switchToDark': const LocalizedText({'en': 'Switch to dark theme', 'es': 'Cambiar a tema oscuro'}),
    'language': const LocalizedText({'en': 'Language', 'es': 'Idioma'}),
    'present': const LocalizedText({'en': 'Present', 'es': 'Actualidad'}),
    'liveDemo': const LocalizedText({'en': 'Live demo', 'es': 'Demo'}),
    'sourceCode': const LocalizedText({'en': 'Source code', 'es': 'Código fuente'}),
    'credential': const LocalizedText({'en': 'View credential', 'es': 'Ver credencial'}),
    'role': const LocalizedText({'en': 'Role', 'es': 'Rol'}),
    'highlights': const LocalizedText({'en': 'Highlights', 'es': 'Logros'}),
    'technologies': const LocalizedText({'en': 'Technologies', 'es': 'Tecnologías'}),
    'featured': const LocalizedText({'en': 'Featured', 'es': 'Destacado'}),
    'opensInNewTab': const LocalizedText({'en': '(opens in a new tab)', 'es': '(se abre en una pestaña nueva)'}),
    'backToTop': const LocalizedText({'en': 'Back to top', 'es': 'Volver arriba'}),
  };

  final Map<String, LocalizedText> _values;

  String get(String key, String locale) => (_values[key] ?? LocalizedText.all(key)).resolve(locale);
}

class NavItem {
  const NavItem({required this.id, required this.label, required this.enabled});

  factory NavItem.fromJson(JsonReader r) =>
      NavItem(id: r.string('id'), label: r.text('label'), enabled: r.boolean('enabled', fallback: true));

  /// ID of the target section (`about`, `skills`, `projects`, `experience`,
  /// `education` or `contact`).
  final String id;
  final LocalizedText label;
  final bool enabled;
}

// ---------------------------------------------------------------------------
// Shared value types
// ---------------------------------------------------------------------------

class ImageRef {
  const ImageRef({required this.src, this.alt, this.width, this.height});

  /// Returns null (image hidden) when `src` is missing or not a safe URL.
  static ImageRef? fromJson(JsonReader? r) {
    if (r == null) return null;
    final src = safeUrl(r.optionalString('src'));
    if (src == null) return null;
    return ImageRef(src: src, alt: r.optionalText('alt'), width: _int(r, 'width'), height: _int(r, 'height'));
  }

  final String src;

  /// Null means decorative (rendered with `alt=""`).
  final LocalizedText? alt;
  final int? width;
  final int? height;
}

class Cta {
  const Cta({required this.label, required this.target});

  static Cta? fromJson(JsonReader? r) {
    if (r == null) return null;
    final label = r.optionalText('label');
    final target = r.optionalString('target');
    if (label == null || target == null) return null;
    return Cta(label: label, target: target);
  }

  final LocalizedText label;

  /// A section ID (rendered as `#id`) or a safe URL.
  final String target;

  String? get href => target.contains('/') || target.contains(':') ? safeUrl(target) : '#$target';
}

class Fact {
  const Fact({required this.label, required this.value});

  factory Fact.fromJson(JsonReader r) => Fact(label: r.text('label'), value: r.text('value'));

  final LocalizedText label;
  final LocalizedText value;
}

class SocialLink {
  const SocialLink({required this.id, required this.label, required this.url});

  static SocialLink? fromJson(JsonReader r) {
    final url = safeUrl(r.optionalString('url'));
    if (url == null) return null;
    return SocialLink(id: r.string('id'), label: r.string('label'), url: url);
  }

  final String id;
  final String label;
  final String url;
}

// ---------------------------------------------------------------------------
// Sections
// ---------------------------------------------------------------------------

class HeroContent {
  const HeroContent({
    required this.name,
    required this.role,
    this.eyebrow,
    this.description,
    this.availability,
    this.location,
    this.artwork,
    this.primaryCta,
    this.secondaryCta,
    this.status = const [],
  });

  factory HeroContent.fromJson(JsonReader r) {
    final availability = r.optionalObject('availability');
    return HeroContent(
      name: r.string('name'),
      role: r.text('role'),
      eyebrow: r.optionalText('eyebrow'),
      description: r.optionalText('description'),
      availability: availability != null && availability.boolean('enabled', fallback: true)
          ? availability.optionalText('label')
          : null,
      location: r.optionalText('location'),
      artwork: ImageRef.fromJson(r.optionalObject('artwork')),
      primaryCta: Cta.fromJson(r.optionalObject('primaryCta')),
      secondaryCta: Cta.fromJson(r.optionalObject('secondaryCta')),
      status: r.objects('status', Fact.fromJson),
    );
  }

  final String name;
  final LocalizedText role;
  final LocalizedText? eyebrow;
  final LocalizedText? description;

  /// Availability label; null hides the badge.
  final LocalizedText? availability;
  final LocalizedText? location;
  final ImageRef? artwork;
  final Cta? primaryCta;
  final Cta? secondaryCta;

  /// Rows of the small HUD/status card next to the artwork.
  final List<Fact> status;
}

class AboutContent {
  const AboutContent({required this.enabled, this.title, this.biography, this.avatar, this.facts = const []});

  factory AboutContent.fromJson(JsonReader? r) {
    if (r == null) return const AboutContent(enabled: false);
    return AboutContent(
      enabled: r.boolean('enabled', fallback: true),
      title: r.optionalText('title'),
      biography: r.optionalText('biography'),
      avatar: ImageRef.fromJson(r.optionalObject('avatar')),
      facts: r.objects('facts', Fact.fromJson),
    );
  }

  final bool enabled;
  final LocalizedText? title;

  /// Paragraphs are separated by a blank line (`\n\n`).
  final LocalizedText? biography;
  final ImageRef? avatar;
  final List<Fact> facts;

  bool get isVisible => enabled && (biography != null || facts.isNotEmpty);
}

class SkillsContent {
  const SkillsContent({required this.enabled, this.title, this.groups = const []});

  factory SkillsContent.fromJson(JsonReader? r) {
    if (r == null) return const SkillsContent(enabled: false);
    return SkillsContent(
      enabled: r.boolean('enabled', fallback: true),
      title: r.optionalText('title'),
      groups: r.objects('groups', SkillGroup.fromJson).where((g) => g.skills.isNotEmpty).toList(),
    );
  }

  final bool enabled;
  final LocalizedText? title;
  final List<SkillGroup> groups;

  bool get isVisible => enabled && groups.isNotEmpty;
}

class SkillGroup {
  const SkillGroup({required this.id, required this.title, required this.skills});

  factory SkillGroup.fromJson(JsonReader r) => SkillGroup(
    id: r.string('id'),
    title: r.text('title'),
    skills: r.list('skills', Skill.parse).nonNulls.toList(),
  );

  final String id;
  final LocalizedText title;
  final List<Skill> skills;
}

class Skill {
  const Skill({required this.name, this.level});

  /// Accepts `"Dart"` or `{"name": "Dart", "level": {"en": "Primary", ...}}`.
  static Skill? parse(Object? value, String path) {
    if (value is String) return value.trim().isEmpty ? null : Skill(name: value.trim());
    final r = JsonReader.of(value, path);
    return Skill(name: r.string('name'), level: r.optionalText('level'));
  }

  final String name;
  final LocalizedText? level;
}

class ProjectsContent {
  const ProjectsContent({required this.enabled, this.title, this.items = const []});

  factory ProjectsContent.fromJson(JsonReader? r) {
    if (r == null) return const ProjectsContent(enabled: false);
    return ProjectsContent(
      enabled: r.boolean('enabled', fallback: true),
      title: r.optionalText('title'),
      items: r.objects('items', Project.fromJson),
    );
  }

  final bool enabled;
  final LocalizedText? title;

  /// Rendered in JSON order.
  final List<Project> items;

  bool get isVisible => enabled && items.isNotEmpty;
}

class Project {
  const Project({
    required this.id,
    required this.title,
    required this.summary,
    this.featured = false,
    this.category,
    this.description,
    this.role,
    this.technologies = const [],
    this.image,
    this.highlights = const [],
    this.demoUrl,
    this.repositoryUrl,
    this.period,
    this.status,
  });

  factory Project.fromJson(JsonReader r) {
    final links = r.optionalObject('links');
    return Project(
      id: r.string('id'),
      title: r.text('title'),
      summary: r.text('summary'),
      featured: r.boolean('featured', fallback: false),
      category: r.optionalText('category'),
      description: r.optionalText('description'),
      role: r.optionalText('role'),
      technologies: r.strings('technologies'),
      image: ImageRef.fromJson(r.optionalObject('image')),
      highlights: r.texts('highlights'),
      demoUrl: safeUrl(links?.optionalString('demo')),
      repositoryUrl: safeUrl(links?.optionalString('repository')),
      period: r.optionalText('period'),
      status: r.optionalText('status'),
    );
  }

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
  final bool featured;
  final LocalizedText? category;
  final LocalizedText? description;
  final LocalizedText? role;
  final List<String> technologies;
  final ImageRef? image;
  final List<LocalizedText> highlights;
  final String? demoUrl;
  final String? repositoryUrl;
  final LocalizedText? period;
  final LocalizedText? status;
}

class ExperienceContent {
  const ExperienceContent({required this.enabled, this.title, this.emptyMessage, this.items = const []});

  factory ExperienceContent.fromJson(JsonReader? r) {
    if (r == null) return const ExperienceContent(enabled: false);
    return ExperienceContent(
      enabled: r.boolean('enabled', fallback: true),
      title: r.optionalText('title'),
      emptyMessage: r.optionalText('emptyMessage'),
      items: r.objects('items', ExperienceItem.fromJson),
    );
  }

  final bool enabled;
  final LocalizedText? title;

  /// Shown instead of the timeline when there are no items. Without it, an
  /// empty experience section is hidden.
  final LocalizedText? emptyMessage;

  /// Rendered in JSON order: keep newest first.
  final List<ExperienceItem> items;

  bool get isVisible => enabled && (items.isNotEmpty || emptyMessage != null);
}

class ExperienceItem {
  const ExperienceItem({
    required this.id,
    required this.organization,
    required this.role,
    this.type,
    this.location,
    this.startDate,
    this.endDate,
    this.current = false,
    this.description,
    this.achievements = const [],
    this.technologies = const [],
    this.url,
  });

  factory ExperienceItem.fromJson(JsonReader r) => ExperienceItem(
    id: r.string('id'),
    organization: r.string('organization'),
    role: r.text('role'),
    type: r.optionalText('type'),
    location: r.optionalText('location'),
    startDate: r.optionalString('startDate'),
    endDate: r.optionalString('endDate'),
    current: r.boolean('current', fallback: false),
    description: r.optionalText('description'),
    achievements: r.texts('achievements'),
    technologies: r.strings('technologies'),
    url: safeUrl(r.optionalString('url')),
  );

  final String id;
  final String organization;
  final LocalizedText role;
  final LocalizedText? type;
  final LocalizedText? location;

  /// `YYYY`, `YYYY-MM` or free text.
  final String? startDate;
  final String? endDate;
  final bool current;
  final LocalizedText? description;
  final List<LocalizedText> achievements;
  final List<String> technologies;
  final String? url;
}

class EducationContent {
  const EducationContent({required this.enabled, this.title, this.items = const []});

  factory EducationContent.fromJson(JsonReader? r) {
    if (r == null) return const EducationContent(enabled: false);
    return EducationContent(
      enabled: r.boolean('enabled', fallback: true),
      title: r.optionalText('title'),
      items: r.objects('items', EducationItem.fromJson),
    );
  }

  final bool enabled;
  final LocalizedText? title;
  final List<EducationItem> items;

  bool get isVisible => enabled && items.isNotEmpty;
}

class EducationItem {
  const EducationItem({
    required this.id,
    required this.institution,
    required this.qualification,
    this.startDate,
    this.endDate,
    this.description,
    this.credentialUrl,
  });

  factory EducationItem.fromJson(JsonReader r) => EducationItem(
    id: r.string('id'),
    institution: r.string('institution'),
    qualification: r.text('qualification'),
    startDate: r.optionalString('startDate'),
    endDate: r.optionalString('endDate'),
    description: r.optionalText('description'),
    credentialUrl: safeUrl(r.optionalString('credentialUrl')),
  );

  final String id;
  final String institution;
  final LocalizedText qualification;
  final String? startDate;
  final String? endDate;
  final LocalizedText? description;
  final String? credentialUrl;
}

class ContactContent {
  const ContactContent({required this.enabled, this.title, this.description, this.email, this.socials = const []});

  factory ContactContent.fromJson(JsonReader? r) {
    if (r == null) return const ContactContent(enabled: false);
    final email = r.optionalString('email');
    return ContactContent(
      enabled: r.boolean('enabled', fallback: true),
      title: r.optionalText('title'),
      description: r.optionalText('description'),
      email: email != null && _emailPattern.hasMatch(email) ? email : null,
      socials: r.list('socials', (v, p) => SocialLink.fromJson(JsonReader.of(v, p))).nonNulls.toList(),
    );
  }

  final bool enabled;
  final LocalizedText? title;
  final LocalizedText? description;
  final String? email;
  final List<SocialLink> socials;

  bool get isVisible => enabled && (email != null || socials.isNotEmpty);
}

class Footer {
  const Footer({this.copyrightName, this.note, this.showSocials = false});

  factory Footer.fromJson(JsonReader? r) {
    if (r == null) return const Footer();
    return Footer(
      copyrightName: r.optionalString('copyrightName'),
      note: r.optionalText('note'),
      showSocials: r.boolean('showSocials', fallback: false),
    );
  }

  final String? copyrightName;
  final LocalizedText? note;
  final bool showSocials;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Returns [url] if it is safe to render as a link or image source:
/// `http(s)://`, `mailto:` or a root-relative path (`/images/...`).
/// Anything else (`javascript:`, `data:`, malformed) returns null.
String? safeUrl(String? url) {
  if (url == null) return null;
  final trimmed = url.trim();
  if (trimmed.startsWith('/') && !trimmed.startsWith('//')) return trimmed;
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;
  if ((uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty) return trimmed;
  if (uri.scheme == 'mailto' && uri.path.contains('@')) return trimmed;
  return null;
}

/// True for absolute `http(s)` URLs, which open in a new tab.
bool isExternalUrl(String url) => url.startsWith('http://') || url.startsWith('https://');

int? _int(JsonReader r, String key) {
  final value = r.json[key];
  return value is int ? value : null;
}

String _stripTrailingSlash(String url) => url.endsWith('/') ? url.substring(0, url.length - 1) : url;

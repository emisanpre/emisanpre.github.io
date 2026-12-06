# emisanpre.github.io

[![Deploy to GitHub Pages](https://github.com/emisanpre/emisanpre.github.io/actions/workflows/deploy.yml/badge.svg?branch=main)](https://github.com/emisanpre/emisanpre.github.io/actions/workflows/deploy.yml)

Personal portfolio of Emilio Santillana, built in Dart with [Jaspr](https://jaspr.site) as a fully static site and hosted on GitHub Pages.

**Live site:** https://emisanpre.github.io

> One-page bilingual portfolio (English at `/`, Spanish at `/es/`) with a pixel-cyberpunk look. **All content comes from one JSON file, [`content/portfolio.json`](content/portfolio.json)**; see [Editing content](#editing-content). Design rules: [`DESIGN.md`](DESIGN.md).

## Tech stack

| Tool | Version | Notes |
| --- | --- | --- |
| [Dart SDK](https://dart.dev) | 3.14 | CI pins `3.14.0`. |
| [Jaspr](https://pub.dev/packages/jaspr) | `0.24.0-beta.2` | Web framework with a Flutter-like component model that renders plain HTML and CSS. |
| [jaspr_router](https://pub.dev/packages/jaspr_router) | `0.10.0-beta.2` | Multi-page routing: each route is pre-rendered to its own HTML file. |
| [jaspr_builder](https://pub.dev/packages/jaspr_builder) / [jaspr_cli](https://pub.dev/packages/jaspr_cli) | `0.24.0-beta.2` | Code generation and the `jaspr` CLI, pinned as dev dependencies. |
| [jaspr_lints](https://pub.dev/packages/jaspr_lints) + [lints](https://pub.dev/packages/lints) | — | Static analysis (`analysis_options.yaml`). |

**Why the beta?** The stable Jaspr 0.23.x line doesn't resolve its dependencies on Dart ≥ 3.14 (`jaspr_builder` 0.23 needs `analyzer` ^12, while the `build_web_compilers` that supports Dart 3.14 needs ≥ 13). When Jaspr 0.24 stable is released, `jaspr`, `jaspr_builder`, `jaspr_cli` and `jaspr_router` should be bumped together.

**Static mode.** `pubspec.yaml` sets `jaspr.mode: static`: every page is pre-rendered to HTML at build time, so the output is plain files that any static host can serve. There are no `@client` components, so the site ships **no Jaspr client bundle**: the only JavaScript is a ~2 KB inline script (`siteScript` in `lib/components/theme_toggle.dart`) for the dark/light toggle and for closing the mobile menu. Without JavaScript the theme follows the system preference and the menu still works.

## Prerequisites

- [Dart SDK](https://dart.dev/get-dart) 3.14.x
- Git

You don't need a global `jaspr` install: the CLI is a dev dependency of the project and is run with `dart run jaspr_cli:jaspr …`. A globally installed `jaspr` may be a different version and reject the project.

## Getting started

```bash
git clone https://github.com/emisanpre/emisanpre.github.io.git
cd emisanpre.github.io
dart pub get
dart run jaspr_cli:jaspr serve
```

The dev server runs at http://localhost:8080 (English) and http://localhost:8080/es/ (Spanish); change the port with `--port`. Edits to `content/portfolio.json` show up when you refresh the browser.

## Build

```bash
dart run jaspr_cli:jaspr build
```

The pre-rendered site is written to `build/jaspr/` (`index.html` for English, `es/index.html` for Spanish, plus assets). All JSON content is baked into the HTML: there is no runtime fetch.

## Editing content

Everything on the page (name, role, bio, skills, projects, experience, education, contact links, SEO tags and even button labels) comes from **`content/portfolio.json`**. To change the site, edit that file:

1. Run `dart run jaspr_cli:jaspr serve` and open http://localhost:8080 (and `/es/`).
2. Edit `content/portfolio.json` and refresh the browser.
3. Add, remove or reorder entries in the lists (`projects.items`, `experience.items`, …): the page follows the JSON order.
4. Run `dart test` and `dart run jaspr_cli:jaspr build` before pushing. If the JSON is invalid, the build fails with the exact path of the problem (e.g. `Invalid portfolio.json at "projects.items[2].title": required text is missing or empty`), so a broken file never deploys.

Images go in `web/images/` and are referenced as `"/images/my-file.png"`. Entries marked `[Placeholder]` are sample data to replace.

### Rules

- **Text** fields marked *L* below accept either a plain string (`"Flutter"`, used for every language) or a per-language object (`{"en": "About", "es": "Sobre mí"}`). A missing Spanish translation falls back to English.
- **Optional** fields can be omitted or set to `null`; the page simply leaves them out.
- **Hiding a section:** set `"enabled": false`, or leave its list empty. The section and its navigation link disappear.
- **Links** must be `https://…`, `http://…`, `mailto:…` or a site path starting with `/`. Anything else is ignored.
- `id`s must be unique within their list (use lowercase-with-dashes).
- Dates (`startDate`, `endDate`) are `"YYYY"` or `"YYYY-MM"` (shown as "Jan 2025" / "ene 2025"); any other text is shown as written.

### Schema

| Key | Fields (`?` = optional, *L* = localized text) |
| --- | --- |
| `site` | `brand`, `url` (canonical site URL), `defaultLocale`? (`"en"`), `locales`? (`["en","es"]`; default served at `/`, others at `/<code>/`), `tagline`? *L*, `seo`: { `title` *L*, `description` *L*, `ogImage`? (social preview, 1200×630; `/images/…` is made absolute with `url`), `ogImageAlt`? *L* } |
| `navigation[]` | `id` (one of `about`, `skills`, `projects`, `experience`, `education`, `contact`), `label` *L*, `enabled`? |
| `ui`? | Overrides for interface labels: `skipToContent`, `menu`, `mainNavigation`, `themeLight` / `themeDark` (theme button text: the theme it switches *to*), `switchToLight` / `switchToDark` (its accessible name), `language`, `present`, `liveDemo`, `sourceCode`, `credential`, `role`, `highlights`, `technologies`, `featured`, `opensInNewTab`, `backToTop` (all *L*; built-in EN/ES defaults) |
| `hero` | `name`, `role` *L*, `eyebrow`? *L*, `description`? *L*, `location`? *L*, `availability`? { `enabled`, `label` *L* }, `artwork`? *image*, `status[]`? { `label` *L*, `value` *L* }, `primaryCta`? / `secondaryCta`? { `label` *L*, `target` (section id or URL) } |
| `about`? | `enabled`?, `title`? *L*, `biography`? *L* (blank line = new paragraph), `avatar`? *image*, `facts[]`? { `label` *L*, `value` *L* } |
| `skills`? | `enabled`?, `title`? *L*, `groups[]`: { `id`, `title` *L*, `skills[]`: `"Dart"` or { `name`, `level`? *L* } } |
| `projects`? | `enabled`?, `title`? *L*, `items[]`: { `id`, `title` *L*, `summary` *L*, `featured`?, `category`? *L*, `description`? *L*, `role`? *L*, `technologies[]`?, `image`? *image*, `highlights[]`? *L*, `links`? { `demo`?, `repository`? }, `period`? *L*, `status`? *L* } |
| `experience`? | `enabled`?, `title`? *L*, `emptyMessage`? *L* (shown when there are no items; otherwise an empty section is hidden), `items[]` (newest first): { `id`, `organization`, `role` *L*, `type`? *L*, `location`? *L*, `startDate`?, `endDate`?, `current`?, `description`? *L*, `achievements[]`? *L*, `technologies[]`?, `url`? } |
| `education`? | `enabled`?, `title`? *L*, `items[]`: { `id`, `institution`, `qualification` *L*, `startDate`?, `endDate`?, `description`? *L*, `credentialUrl`? } |
| `contact`? | `enabled`?, `title`? *L*, `description`? *L*, `email`?, `socials[]`? { `id`, `label`, `url` } |
| `footer`? | `copyrightName`? (defaults to `hero.name`), `note`? *L*, `showSocials`? |

*image* = { `src` (e.g. `/images/x.png`), `alt`? *L* (omit for decorative images), `width`?, `height`? }

Example: add a project by appending to `projects.items`:

```json
{
  "id": "my-app",
  "title": "My App",
  "summary": { "en": "What it does.", "es": "Qué hace." },
  "technologies": ["Flutter", "Dart"],
  "image": { "src": "/images/my-app.png", "alt": { "en": "Home screen", "es": "Pantalla de inicio" } },
  "links": { "repository": "https://github.com/emisanpre/my-app" }
}
```

## Project structure

```text
.
├── content/portfolio.json       # ALL site content (edit this)
├── DESIGN.md                    # Visual / UX design rules
├── CLAUDE.md                    # Project, engineering and workflow conventions
├── lib/
│   ├── main.server.dart         # Server (pre-render) entrypoint: Document shell
│   ├── main.server.options.dart # Generated by jaspr_builder — don't edit by hand
│   ├── app.dart                 # Router: one pre-rendered route per locale (/ and /es)
│   ├── models/                  # Typed models + JSON parsing (pure Dart)
│   ├── data/portfolio_loader.dart  # Reads content/portfolio.json at build time (dart:io)
│   ├── pages/portfolio_page.dart   # One-page layout + <head> SEO/Open Graph
│   ├── sections/                # hero, about, skills, projects, experience, education, contact
│   ├── components/              # header, footer, theme toggle + inline site script, shared UI
│   └── constants/theme.dart     # Design tokens (CSS variables) and global styles
├── test/                        # Model/parsing tests and server-render tests
├── tool/og-image/               # Source of web/images/og-image.png (social preview)
├── web/                         # Static assets copied as-is (favicon, images/)
├── analysis_options.yaml        # Lints and formatter settings
└── pubspec.yaml                 # Dependencies and Jaspr config (mode: static)
```

Styles are written in Dart with `@css`: tokens and global styles in `lib/constants/theme.dart`, component styles as a `static List<StyleRule> get styles` getter.

## Deployment

The site is deployed by GitHub Actions ([`.github/workflows/deploy.yml`](.github/workflows/deploy.yml)), with Pages configured to use **GitHub Actions** as its source:

- **Triggers:** every push to `main`, pull requests to `main` (checks only, never deployed), or a manual run from the Actions tab (`workflow_dispatch`; deploys only when run on `main`).
- **Build job:** installs Dart 3.14.0, runs `dart pub get`, `dart analyze`, `dart test` and `dart run jaspr_cli:jaspr build`. A failing check stops the job, so nothing is deployed. It then drops unused build leftovers (`build/jaspr/packages`, `.dart_tool`) and, on `main`, uploads `build/jaspr` as the Pages artifact.
- **Deploy job:** on `main` only, publishes the artifact with `actions/deploy-pages` to the `github-pages` environment.
- **Concurrency:** deploys share the `pages` group with `cancel-in-progress: false`, so only one deploy runs at a time and an in-progress deploy is allowed to finish. PR checks use their own per-PR group.

Because this is a user site, it's served from the root path (`/`). No `.nojekyll` file is needed, since Actions deploys don't go through Jekyll.

## Code quality

Before committing, all of these must come out clean:

```bash
dart format lib test
dart analyze
dart test
```

The formatter uses a 120-character line width (`analysis_options.yaml`). The analyzer runs the `lints` recommended set plus the `jaspr_lints` plugin.

## AI tooling

- [`CLAUDE.md`](CLAUDE.md) documents the project's conventions, commands and versions for AI coding agents, along with an index of the Jaspr docs. It's the source of truth for how to work in this repo.
- `.claude/skills/` contains the official Jaspr agent skills (fundamentals, pre-rendering and hydration, styling, JS interop, HTML conversion, jaspr_content, best practices, web design guidelines). They were installed with `jaspr install-skills --agent claude-code` and are overwritten on reinstall, so don't edit them by hand. They describe the stable Jaspr API; where they conflict with the 0.24 beta, the project's code wins.
- Jaspr also publishes docs for LLMs at https://jaspr.site/llms.txt.

## Contributing

This is a personal site, but issues and suggestions are welcome. If you open a pull request:

- Keep `dart format lib test`, `dart analyze` and `dart test` clean.
- Keep the site free of `@client` components unless something truly needs Dart on the client; small behavior goes in the inline site script.
- Write commit messages in the imperative mood (e.g. "Add projects page").
- Don't add AI co-author trailers or "Generated with …" lines to commits or PRs.

See [`CLAUDE.md`](CLAUDE.md) for the full set of conventions.

## License

No license file is included, so all rights are reserved.

# Design System --- EMILIO.EXE

> This file holds the **visual and UX rules** (identity, palette, typography,
> layout, components, motion, responsive, accessibility, tone). Project,
> engineering, content-file and workflow rules live in [`CLAUDE.md`](CLAUDE.md);
> the JSON schema is documented in [`README.md`](README.md#editing-content).

**Product:** One-page personal portfolio\
**Framework:** Jaspr (Dart)\
**Visual direction:** Pixel cyberpunk / retro-futuristic\
**Layout:** Conventional single-page website with vertical scrolling\
**Languages:** English (default), Spanish (secondary)\
**Themes:** Dark and light\
**Content source:** A single JSON file (`content/portfolio.json`);
portfolio content must not be hardcoded in UI components.

------------------------------------------------------------------------

## 1. Product vision

Create a polished, professional developer portfolio that feels like a
futuristic operating-system interface inspired by 1990s pixel-art games,
cyberpunk cityscapes, RPG status panels, and retro terminals.

The website must remain a portfolio first and a visual experience
second. Visitors should immediately understand: - Who the developer
is. - What kind of software they build. - Which technologies they use. -
What projects and experience they have. - How to contact them.

Use pixel-art motifs, neon accents, HUD-like labels, terminal-inspired
details, and subtle motion. Avoid making the site difficult to read or
navigate. Do not turn the whole site into a game or require visitors to
interact with a game mechanic to access information.

**Working identity:** `EMILIO.EXE`\
**Suggested tagline:**
`Building digital experiences, one pixel at a time.`

All personal facts, dates, links, skills, project details, and
experience entries are placeholders until the owner supplies real data.
Never invent career history, metrics, clients, or achievements.

------------------------------------------------------------------------

## 2. Art direction

### Overall atmosphere

-   Futuristic night city, pixel-art skyline, subtle rain and
    atmospheric glow.
-   Dark surfaces with restrained purple and electric-blue neon.
-   Retro terminal / RPG interface cues: status labels, thin borders,
    pixel corners, small system readouts.
-   Modern spacing and readable typography to balance the retro
    treatment.
-   Project screenshots must remain genuine screenshots. Do not pixelate
    product screenshots merely to fit the theme.

### Color tokens

Use semantic design tokens rather than scattering hex values through
components.

  Token               Dark value   Light value   Purpose
  ------------------- ------------ ------------- -------------------------
  `background`        `#090914`    `#F4F2FA`     Main page background
  `surface`           `#141428`    `#FFFFFF`     Cards and panels
  `surfaceElevated`   `#1C1B35`    `#ECEAF5`     Elevated panels
  `textPrimary`       `#E5E7EB`    `#171526`     Main text
  `textSecondary`     `#A6A6BD`    `#5D5B70`     Supporting text
  `border`            `#34324F`    `#D8D4E7`     Panel outlines
  `primary`           `#A855F7`    `#7E22CE`     Main accent / actions
  `secondary`         `#38BDF8`    `#0369A1`     Links / information
  `highlight`         `#F472B6`    `#BE185D`     Rare emphasis
  `success`           `#4ADE80`    `#15803D`     Online / success status

Light mode is not a simple inversion. It should feel like a bright
futuristic interface: cool off-white canvas, white panels, muted
lavender surfaces, dark readable text, and controlled purple/blue
accents. Preserve the same hierarchy and visual identity in both themes.

### Typography

Use three roles: - **Pixel display face** (e.g. Press Start 2P): tiny
labels, section codes, short hero accents, decorative microcopy only. -
**UI / heading face** (e.g. Space Grotesk): headings and navigation. -
**Monospace face** (e.g. JetBrains Mono): code-like labels, dates,
metadata, terminal, technical tags.

Do not use pixel fonts for paragraphs, long project descriptions, or
small mobile body text. Body text must remain comfortable to read.

### Pixel-art treatment

-   Prefer crisp pixel-art assets with nearest-neighbor rendering where
    supported.
-   Use pixel-art borders, corner treatments, separators, icons, and
    small sprite illustrations.
-   Use CSS effects sparingly: scanlines, subtle glow, restrained
    glitch, and small ambient particles.
-   Do not place scanlines or animated noise over body copy.
-   Provide reduced-motion behavior and avoid flashing effects.

------------------------------------------------------------------------

## 3. Page architecture and content sections

The site is one page with a sticky or fixed header and anchor/scroll
navigation. The page should work as a conventional website even when
JavaScript enhancements are unavailable.

### 3.1 Header / navigation

-   Brand mark: `EMILIO.EXE` (configurable from JSON).
-   Navigation anchors: About, Skills, Projects, Experience, Contact.
-   Language control: EN / ES.
-   Theme control: Dark / Light, with an optional System setting if
    implemented.
-   Mobile navigation: accessible menu button and compact panel.
-   Header should remain visually light and not dominate the hero.

### 3.2 Hero

Two-column desktop composition: - Left: eyebrow label, name, role,
concise intro, primary CTA to projects, secondary CTA to contact. -
Right: pixel-art character or cyberpunk workstation illustration. -
Background: optional city skyline artwork, subtle gradient, restrained
atmospheric effects. - Small HUD/status card may show role, location,
availability, or primary technology, but only when supplied in JSON.

On mobile, stack content and artwork. Keep name, role, and primary CTA
visible early.

### 3.3 About / profile

-   Short biography.
-   Optional profile image/avatar.
-   Optional location, availability, current focus, and interests.
-   Optional profile facts presented as small status cards.
-   Do not invent player levels, XP, years of experience, or other game
    stats. RPG styling is decorative only.

### 3.4 Skills

-   Group skills into categories such as Mobile Development,
    Architecture, Backend & Tools, and Design.
-   Display as compact tags, skill nodes, or a visual skill tree.
-   Skill names and categories come from JSON.
-   Do not display arbitrary percentage bars unless the owner explicitly
    provides a meaningful, defensible value. Prefer labels such as
    `Primary`, `Experienced`, or `Familiar` only if supplied in data.

### 3.5 Projects

Projects are a primary portfolio section. Each project card should
support: - Title. - Short summary. - Detailed description. - Role /
contribution. - Technologies. - Image or gallery. - Optional status,
date, category. - Optional live demo and source repository URLs. -
Optional highlights / outcomes.

Visual treatment: quest / mission card, but content must read like a
real software case study. Project images must be real product
screenshots or owner-provided illustrations. Provide useful alt text.

### 3.6 Experience

-   Chronological timeline, newest first.
-   Company / organization, role, employment type, dates, location
    (optional).
-   Description and achievements.
-   Technologies used (optional).
-   Entries may represent employment, freelance work, internships, or
    volunteering, as specified by the data.

If no experience entries exist, hide the section or show a neutral
owner-configured message. Do not fabricate timeline entries.

### 3.7 Education / certifications (optional)

-   Render only if data exists and the section is enabled.
-   Institution, qualification, dates, description, credential URL
    (optional).

### 3.8 Contact

-   Clear invitation to get in touch.
-   Email and social links from JSON.
-   CTA buttons with accessible labels.
-   Do not build a contact form unless a real submission endpoint is
    configured.

### 3.9 Footer

-   Configurable copyright name and year behavior.
-   Social links may be repeated only if useful.
-   Small system-style status line is optional and decorative.

------------------------------------------------------------------------

## 4. Interaction and motion

Use motion to reinforce the cyberpunk identity, not to slow down the
site.

Recommended: - Smooth scrolling for anchor navigation, respecting
`prefers-reduced-motion`. - Subtle hero artwork float / ambient glow. -
Small hover transitions on cards and buttons. - Mild glitch on the brand
mark only, preferably on hover or initial load. - Optional terminal
easter egg with a few commands (`help`, `projects`, `contact`) that
scroll to sections. It must be optional and never the only way to
navigate. - Optional custom pixel cursor on desktop only; preserve
normal pointer behavior and do not interfere with selection or
accessibility.

Avoid: - Full-screen loading sequences. - Forced sound. - Cursor
replacement on touch devices. - Excessive parallax, flashing, or
continuous high-cost animations. - Interactions that hide content or
make keyboard navigation difficult.

------------------------------------------------------------------------

## 5. Responsive behavior

### Desktop

-   Max content width around 1120--1240px.
-   Hero can use a two-column layout.
-   Skills may use grouped columns.
-   Projects may use a two- or three-column grid depending on card
    width.
-   Keep vertical rhythm generous.

### Tablet

-   Reduce gutters and grid columns.
-   Preserve clear section hierarchy.
-   Hero may remain two-column only when there is sufficient width.

### Mobile

-   Single-column layout.
-   Compact header with accessible menu.
-   Stack project cards and timeline entries.
-   Use touch-friendly controls (minimum target around 44px).
-   Remove or simplify decorative background effects if they affect
    performance.
-   Avoid horizontal overflow, tiny text, and hover-only information.

------------------------------------------------------------------------

## 6. Accessibility and quality

-   Semantic landmarks and heading hierarchy.
-   Keyboard-accessible navigation and controls.
-   Visible focus states using the accent palette.
-   Sufficient text/background contrast in both themes.
-   Meaningful alt text for informative images; empty alt for decorative
    images.
-   Theme and language controls must have accessible names.
-   Respect `prefers-reduced-motion`.
-   Do not communicate status by color alone.
-   External links should be identifiable and have appropriate behavior.
-   Test at narrow mobile widths and desktop widths.
-   Optimize images and avoid unnecessary animation / layout shifts.

------------------------------------------------------------------------

## 7. Bilingual content requirements

-   English is the default language on first visit.
-   Spanish is the secondary language.
-   Provide a visible EN / ES toggle in the header.
-   All visitor-facing copy must be localized: navigation, buttons,
    section headings, labels, empty states, project content, experience
    content, accessibility labels, and metadata.
-   Keep both translations in the JSON data source.
-   Do not translate proper names, company names, product names,
    technology names, or URLs.
-   If a Spanish translation is missing, fall back to English rather
    than rendering `null`, an empty string, or a missing key.
-   Use language tags (`en`, `es`) consistently.
-   Update the document language attribute when the selected locale
    changes, if supported by the Jaspr setup.
-   Persist language choice locally if persistence is implemented; do
    not make persistence a requirement for basic operation.

------------------------------------------------------------------------

## 8. Theme behavior

-   Support Light and Dark themes.
-   Dark theme is the visual signature and the default; on a first visit
    the system `prefers-color-scheme` is respected, and the visitor's
    explicit choice wins afterwards.
-   Provide a visible theme toggle. **Label convention: the button shows
    the action, i.e. the theme it switches to**: `☀ Light` / `☀ Claro`
    while the dark theme is active, `☾ Dark` / `☾ Oscuro` while the
    light theme is active. Its accessible name is the full action
    ("Switch to light theme" / "Cambiar a tema claro"). Because the
    label changes with the state, it does not also use `aria-pressed`.
    On phones the button is icon-only; the accessible name stays.
-   Store theme tokens centrally.
-   Persist user preference locally if feasible.
-   Ensure the pixel-art / cyberpunk identity remains recognizable in
    Light mode.
-   Avoid hardcoded colors inside individual content components; use
    theme tokens.

------------------------------------------------------------------------

## 9. Content and data (design view)

-   Every visitor-facing string, including interface labels, comes from
    `content/portfolio.json` (interface labels have built-in EN/ES
    defaults that the `ui` object can override).
-   Visual configuration (tokens, spacing, typography) stays in code, not
    in the content JSON.
-   Sections render in a fixed order: Hero, About, Skills, Projects,
    Experience, Education, Contact, Footer. A section that is disabled or
    has no items is hidden, together with its navigation link, and the
    decorative `0N // NAME` numbering follows the visible sections.
-   Missing optional fields (image, URL, translation, dates) must never
    leave an empty box, a dangling label or the text `null`: the element
    is simply omitted.
-   Placeholder content is marked `[Placeholder]` so it is obvious on the
    page until the owner replaces it.

------------------------------------------------------------------------

## 10. SEO, social and performance (visual side)

-   Localized page title and meta description from JSON.
-   Open Graph image consistent with the identity (optional; add
    `site.seo.ogImage` once artwork exists).
-   Optimize and size images; prefer modern formats; lazy-load
    below-the-fold project imagery.
-   Avoid large animated backgrounds and excessive JavaScript; the hero
    must render quickly.
-   Favicon and social preview artwork consistent with the identity.

------------------------------------------------------------------------

## 11. Definition of done (design)

The design is complete when: - The portfolio is a single scrolling page
with working section navigation. - English loads by default and Spanish
can be selected. - All user-facing content supports both languages with
English fallback. - Dark and light themes both look intentional and
readable. - Missing optional fields do not break layout. - No invented
personal claims or placeholder links are presented as real. - Desktop,
tablet, and mobile layouts are usable. - Keyboard navigation, focus
states, contrast, and reduced-motion preferences are respected. - The
result feels like a polished professional portfolio with a distinctive
pixel-cyberpunk identity.

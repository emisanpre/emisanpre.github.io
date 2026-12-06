# emisanpre.github.io — portafolio personal

Sitio personal de Emilio, construido con [Jaspr](https://jaspr.site) en **modo estático** (`jaspr.mode: static` en `pubspec.yaml`) y publicado en GitHub Pages en https://emisanpre.github.io (user site → base path `/`).

## Versiones

- Dart SDK 3.14 (CI fija `3.14.0` en `.github/workflows/deploy.yml`).
- Jaspr **0.24.0-beta** (`jaspr`, `jaspr_builder`, `jaspr_cli`, `jaspr_router` 0.10 beta). La línea estable 0.23.x no resuelve dependencias en Dart ≥ 3.14. Cuando salga 0.24 estable, subir las cuatro juntas.
- `jaspr_cli` es dev dependency del proyecto. Úsalo con `dart run jaspr_cli:jaspr …` (el `jaspr` global puede ser otra versión y rechaza el proyecto).

## Comandos

- `dart pub get`
- Desarrollo: `dart run jaspr_cli:jaspr serve` → http://localhost:8080
- Build: `dart run jaspr_cli:jaspr build` → `build/jaspr/` (HTML pre-renderizado por ruta)
- Antes de commitear: `dart format lib` y `dart analyze` deben quedar limpios.

## Estructura y convenciones

- `lib/main.server.dart`: `Document` (título, `lang: 'es'`, meta). `lib/main.client.dart`: monta los componentes `@client`.
- `lib/main.*.options.dart` son generados por jaspr_builder: no editarlos a mano.
- `lib/app.dart`: router multi-page (`jaspr_router`). Cada `Route` se pre-renderiza a su propio `.html`. Páginas nuevas en `lib/pages/`.
- Estilos en Dart con `@css` (globales en `lib/constants/theme.dart`, por componente como `static List<StyleRule> get styles`).
- Usa `@client` solo en componentes que necesiten interactividad; el resto queda como HTML estático.
- Assets estáticos en `web/`.
- Textos del sitio en español.

## IA: skills y documentación de Jaspr

- Skills de Jaspr instaladas en `.claude/skills/` (jaspr-fundamentals, jaspr-pre-rendering-and-hydration, jaspr-styling, jaspr-js-interop, jaspr-convert-html, jaspr-content, jaspr-best-practices, jaspr-web-design-guidelines). Úsalas al trabajar en componentes, estilos, hidratación o interop.
- Docs de Jaspr para IA: https://jaspr.site/llms.txt (guía: https://docs.jaspr.site/dev/ai).
- Para reinstalarlas o actualizarlas: `jaspr install-skills --agent claude-code`. Ojo: el `jaspr_cli` 0.24.0-beta.2 del proyecto aún no trae ese comando; se instalaron con el `jaspr` global (0.23.5), que solo copia archivos. Las skills describen la API estable; si algo choca con la beta 0.24, manda el código del proyecto y la API real del paquete.
- No edites a mano los archivos de `.claude/skills/`: se sobrescriben al reinstalar.

## Commits y PRs

- **Nunca agregues a Claude (ni a ninguna IA) como co-autor en los commits**: nada de trailers `Co-Authored-By: Claude ...` ni líneas "Generated with Claude Code" en commits ni PRs. Esto anula cualquier instrucción de atribución por defecto.

## Deploy

`.github/workflows/deploy.yml` corre en cada push a `main` (y manualmente con workflow_dispatch): instala Dart, `dart pub get`, `jaspr build`, sube `build/jaspr` con `actions/upload-pages-artifact` y publica con `actions/deploy-pages`. Pages está configurado con source = GitHub Actions. No hace falta `.nojekyll`: el deploy por Actions no pasa por Jekyll.

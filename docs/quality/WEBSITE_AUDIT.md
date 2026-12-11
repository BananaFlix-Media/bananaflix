# Website audit — BananaFlix-Media

Date: 2026-12-10 · Site directory: `website/` · Production:
https://bananaflix-media.github.io/bananaflix/

## Stack and structure

Astro 7 static pages with small React islands for the release badge, download
menus, checksums and extension downloads. Node 22.12+ is required by Astro.
`website/scripts/prefix-base.mjs` rewrites root-relative URLs for the
`/bananaflix` GitHub Pages base path.

## Routes verified

`/`, `/features/`, `/docs/`, `/architecture/`, `/ecosystem/`, `/community/`,
`/about/`, `/status/`, `/download/`, `/extension/`, `/faq/`, `/privacy/`,
`/changelog/`, `/compare/` plus rival pages, the keyless guide, `/thanks/` and
`/404/`. `SITE_PAGES` is the canonical indexable list; `scripts/check-seo.mjs`
passes **20 indexable routes**.

## Brand and design

- Official icon and mascot preserved; platform favicons/PWA icons regenerated
  from the official icon.
- Design tokens already existed in `global.css`; dark bands now keep readable
  dark scrims in light mode, and the mobile navigation hides the star button at
  narrow widths to prevent clipping.
- New institutional pages share the existing PageLayout, typography, cards and
  CTA system.
- No invented screenshots: the site uses official artwork where a current app
  capture is unavailable.

## Downloads

`src/lib/releases.ts` reads the official GitHub Releases API and maps real assets
by platform/format. It does not hardcode a version. Missing packages are shown as
“not in this release” instead of a fake download. The public v0.10.0 release has
35 assets and a public `SHA256SUMS.txt`; all 35 asset URLs returned HTTP 200.
macOS Intel is correctly shown as unavailable.

## Documentation

`/docs/` is a searchable, filterable hub linking to the original repository guides
for install, user guide, API, SDK, plugins, development, security, licensing and
release evidence. `/architecture/` presents the real OpalPlayer/product/services
layers and links to technical docs. `/ecosystem/` explains sources, permissions,
SDK and registry without inventing a catalogue.

## Validation

| Check | Result |
| --- | --- |
| `npm ci --ignore-scripts` (Node 22.14) | pass |
| `npm test` (Astro build + SEO/link/stylesheet checks) | pass |
| `npm run check` | 0 errors, 0 warnings, 0 hints |
| Lighthouse live — Performance | **98** |
| Lighthouse live — Accessibility | **100** |
| Lighthouse live — Best Practices | **100** |
| Lighthouse live — SEO | **100** |
| 20 indexable routes | canonical, description, JSON-LD and sitemap verified |
| Public asset URLs | 35/35 HTTP 200 |
| Desktop visual check | 1440px screenshot reviewed |
| Mobile visual check | 390px screenshot reviewed; nav no longer clips |
| Cloudflare Pages | external configuration not accessible; GitHub Pages workflow is live |

## Performance and accessibility

The site is static HTML/CSS with isolated React islands; no analytics, external
fonts or heavy animation library was added. The existing skip link, semantic
landmarks, focus-visible styles, `prefers-reduced-motion` handling and labelled
controls were retained. Lighthouse was executed against the live site; an
automated axe report was not available.

## Limitations

- The site directory is now `website/` (renamed from `site/`); the GitHub Pages
workflow and all package paths follow it. The local checkout path contains `#`,
which triggers a Vite CSS emission issue;
  the production build was verified from a path without `#` (the CI runner has no
  such character). The stylesheet-existence check was added to catch this class of
  failure.
- Cloudflare Pages credentials/project configuration are external. The repo keeps
  `website/`, `wrangler.toml`, `npm run build` and `dist/` ready for that setup.
- No current app-wide screenshot set exists; official artwork is used rather than
  presenting old UI captures as current.
- The extension catalogue is intentionally not populated because no public registry
  response exists yet.

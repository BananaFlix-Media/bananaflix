# Website audit — BananaFlix-Media

Date: 2026-12-12 · Release audited: **v0.10.1** · Site directory: `website/` ·
Production: https://bananaflix-media.github.io/bananaflix/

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
- **v0.10.1 unique-artwork pass:** the homepage hero is the only presentation of
  the official mascot. The header, footer and download-confirmation page now use
  the BananaFlix wordmark without repeating the image. Browser/PWA favicons
  remain technical assets; they are not rendered as interface decoration.
- The release badge starts from the version in the repository's `CHANGELOG.md`
  and only accepts a newer GitHub release, so a lagging API cannot make a fresh
  site advertise an older build.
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
“not in this release” instead of a fake download. The historical v0.10.0 release
has 35 assets and a public `SHA256SUMS.txt`; all 35 asset URLs returned HTTP 200.
macOS Intel is correctly shown as unavailable. The v0.10.1 release has 37
assets, including iOS, Android, TV, desktop, ARM64, extension and two SBOMs; all
public URLs and digests were verified. The download copy points at those verified
asset families rather than stale hardcoded names.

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
| Lighthouse live v0.10.1 — Performance | **98** |
| Lighthouse live v0.10.1 — Accessibility | **100** |
| Lighthouse live v0.10.1 — Best Practices | **100** |
| Lighthouse live v0.10.1 — SEO | **100** |
| Live v0.10.1 homepage | `v0.10.1` badge, zero rendered `<img>` elements, one CSS mascot |
| 20 indexable routes | canonical, description, JSON-LD and sitemap verified |
| Public asset URLs | 35/35 HTTP 200 |
| Desktop visual check | 1440px screenshot reviewed |
| Mobile visual check | 390px screenshot reviewed; nav no longer clips |
| v0.10.1 local build | 22 pages built; 20 indexable routes; SEO/link/stylesheet gates pass |
| v0.10.1 TypeScript/Astro | 41 files checked, 0 errors, 0 warnings, 0 hints |
| v0.10.1 unique artwork | mascot once in the hero; no header/footer/thanks repetition |
| v0.10.1 widths | 360, 390, 768, 1440 and 2560 px reviewed; no horizontal overflow or clipped primary controls |
| v0.10.1 live deploy | Site run `48883280369`, success |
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

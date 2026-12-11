# BananaFlix website

The official institutional site is an Astro 7 static build with small React
islands. It is deployed from `website/` to GitHub Pages today; Cloudflare Pages
is the configured external alternative (`npm run deploy` uses Wrangler).

## Commands

```sh
npm ci --ignore-scripts
npm run build      # astro build + prefix-base.mjs
npm test           # build + SEO/link/stylesheet checks
npm run check      # astro check
npm run deploy     # astro build + wrangler pages deploy dist --project-name bananaflix
```

Node **22.12+** is required by Astro 7. The GitHub Actions workflow pins Node 22.

## Structure

```text
src/
  components/     navigation, footer, downloads, release badge, SEO
  layouts/        PageLayout.astro
  pages/          routes, docs hub, architecture, ecosystem, status
  lib/            site metadata, release/API helpers, changelog
  styles/         design tokens (global.css) and Tailwind entry
public/           favicon, PWA icons, brand artwork, robots, manifest
scripts/          SEO checks and GitHub Pages base-path postprocessor
```

## Routes

The canonical route list is `src/lib/site.ts` (`SITE_PAGES`). Every indexable
page must exist in that list; `scripts/check-seo.mjs` verifies the sitemap,
canonical URL, descriptions, structured data, images and internal links. New
pages also need a `pageFor()` entry and a metadata record.

## Product data

`src/lib/releases.ts` fetches the public GitHub Releases API and maps real assets
to platforms. It does not hardcode a version or a download URL. When the API is
unavailable, the UI keeps a link to the official releases page. `SHA256SUMS.txt`
is offered as a real asset; per-file hashes come from the release asset digest
where available.

## Base path

The production site is a GitHub Pages project site under `/bananaflix`. Astro
`base` is `/bananaflix`; `scripts/prefix-base.mjs` rewrites root-relative URLs in
the built HTML. The SEO check verifies the stylesheet files exist. A local
checkout whose path contains `#` can trigger a Vite asset-emission bug; build
from a path without `#` for visual verification (CI does).

## Cloudflare Pages

External project configuration should use:

- Root directory: `website`
- Build command: `npm run build`
- Output directory: `dist`
- Branch: `main`

`wrangler.toml` documents the Pages project name. Deployment credentials are not
stored in the repository. The GitHub Pages workflow is the verified automated
path in this repository.

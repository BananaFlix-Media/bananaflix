export const SITE_URL = "https://bananaflix-media.github.io/bananaflix";
export const SITE_NAME = "BananaFlix Media Player";
export const REPO = "https://github.com/BananaFlix-Media/bananaflix";
export const AUTHOR_URL = "https://github.com/BananaFlix-Media/bananaflix";
export const SOCIAL_IMAGE = "/assets/social-preview.png";

export type SitePage = {
  path: string;
  title: string;
  description: string;
};

// The single source of truth for canonical, indexable pages. sitemap.xml.ts
// consumes this list, and the SEO build check proves every entry exists.
export const SITE_PAGES: SitePage[] = [
  {
    path: "/",
    title: "BananaFlix Media Player — Search, Stream & Play Everything",
    description:
      "BananaFlix is a free, open-source media player for movies, TV, anime, live TV, YouTube, torrents, manga, Jellyfin and Plex—with local AI and no telemetry.",
  },
  {
    path: "/features/",
    title: "BananaFlix Features — Universal Media Search & Streaming",
    description:
      "Explore BananaFlix's universal search, torrent streaming, Jellyfin and Plex playback, live TV, manga, subtitles, local AI, watch parties and browser UI.",
  },
  {
    path: "/guides/keyless-movies-tv/",
    title: "Browse Movies & TV Without a TMDB Key in BananaFlix",
    description:
      "Use BananaFlix 0.6.6 to browse, search and open TV seasons and episodes through Cinemeta without configuring a TMDB catalog key.",
  },
  {
    path: "/compare/",
    title: "BananaFlix vs Jellyfin, Plex, Stremio, Kodi & qBittorrent",
    description:
      "Compare BananaFlix with Jellyfin, Plex, Stremio, Kodi and qBittorrent for universal search, torrent streaming, live TV, manga, local AI and privacy.",
  },
  {
    path: "/compare/jellyfin/",
    title: "BananaFlix vs Jellyfin — Client and Server, Compared",
    description:
      "Jellyfin serves a library you host; BananaFlix plays it alongside torrents, live TV, anime, YouTube and manga. When to run one, the other, or both.",
  },
  {
    path: "/compare/plex/",
    title: "BananaFlix vs Plex — A Free, Local-First Alternative",
    description:
      "Plex is a polished proprietary media server tied to an account. BananaFlix is a GPL-3.0 player that reads your Plex library with no account of its own.",
  },
  {
    path: "/compare/stremio/",
    title: "BananaFlix vs Stremio — Streaming Without Add-on Roulette",
    description:
      "Stremio aggregates streams through add-ons; BananaFlix builds torrent playback, live TV, manga and a local AI into one GPL-3.0 binary. Compare them here.",
  },
  {
    path: "/compare/kodi/",
    title: "BananaFlix vs Kodi — One App Instead of an Add-on Stack",
    description:
      "Kodi is an endlessly extensible home-theater shell; BananaFlix ships search, torrents, live TV, manga and local AI working out of the box. Compare the two.",
  },
  {
    path: "/compare/qbittorrent/",
    title: "BananaFlix vs qBittorrent — Stream Torrents Instead of Waiting",
    description:
      "qBittorrent manages downloads; BananaFlix treats a magnet as playable media and streams it while it downloads. See which fits, or why many keep both.",
  },
  {
    path: "/changelog/",
    title: "BananaFlix Changelog — Release Notes & Version History",
    description:
      "Every BananaFlix release in order, in the terms a user would notice: new features, fixes and platform changes across Linux, macOS and Windows builds.",
  },
  {
    path: "/extension/",
    title: "BananaFlix Connect Extension — Chrome, Edge & Firefox",
    description:
      "Use BananaFlix Connect to send media from Chrome, Edge or Firefox to BananaFlix, add compatible sites as sources, search your media and control playback.",
  },
  {
    path: "/download/",
    title: "Download BananaFlix — Linux, Windows, macOS, Android, iOS and TV",
    description:
      "Download the real BananaFlix release assets: Linux AppImage/DEB/RPM, Windows MSI/ZIP, macOS DMG, Android APK/AAB, iOS IPA, ARM64 and TV packages, with checksums.",
  },
  {
    path: "/faq/",
    title: "BananaFlix Media Player FAQ — Torrents, Plex, Jellyfin & More",
    description:
      "Answers about BananaFlix's torrent streaming, Jellyfin and Plex support, local AI, browser extension, privacy, supported platforms and installation.",
  },
  {
    path: "/privacy/",
    title: "BananaFlix Privacy — Local-First Media Player With No Telemetry",
    description:
      "Learn what BananaFlix stores locally, when it connects to third-party media services, how plugins work and why the app needs no account or telemetry.",
  },
  {
    path: "/docs/",
    title: "BananaFlix Documentation — Install, Use, Build and Extend",
    description:
      "Original BananaFlix documentation for installation, daily use, API, SDK, plugins, architecture, security, development and release verification.",
  },
  {
    path: "/architecture/",
    title: "BananaFlix Architecture — Native Core, Universal Services and Clients",
    description:
      "How BananaFlix separates the OpalPlayer native core, the product layer, universal media services and desktop, mobile, web and TV clients.",
  },
  {
    path: "/ecosystem/",
    title: "BananaFlix Ecosystem — Sources, Plugins, SDK and Registry",
    description:
      "The BananaFlix extension model: source manifests, permissions, bounded execution, Python SDK, registry schemas and signed distribution.",
  },
  {
    path: "/community/",
    title: "BananaFlix Community — Contribute, Report Bugs and Improve Docs",
    description:
      "The confirmed ways to participate in BananaFlix: GitHub issues, pull requests, documentation, translation and private security reports.",
  },
  {
    path: "/about/",
    title: "About BananaFlix — Independent GPL-3.0 Media Ecosystem",
    description:
      "BananaFlix is an independent local-first media ecosystem built on the OpalPlayer core, with preserved upstream credit, copyright and GPL-3.0 licensing.",
  },
  {
    path: "/status/",
    title: "BananaFlix Status — Platforms, Releases and Known Limitations",
    description:
      "A transparent view of BananaFlix 0.10.0: published platforms, formats, unsigned artifacts, macOS Intel status and known validation limits.",
  },
];

export function absoluteUrl(path: string): string {
  const base = SITE_URL.endsWith("/") ? SITE_URL : `${SITE_URL}/`;
  return new URL(String(path).replace(/^\/+/, ""), base).href;
}

export function pageFor(path: string): SitePage {
  const page = SITE_PAGES.find((candidate) => candidate.path === path);
  if (!page) throw new Error(`Missing SEO metadata for ${path}`);
  return page;
}

export function breadcrumbSchema(name: string, path: string, parent?: { name: string; path: string }) {
  const trail = [
    { name: "BananaFlix", path: "/" },
    ...(parent ? [parent] : []),
    { name, path },
  ];
  return {
    "@type": "BreadcrumbList",
    itemListElement: trail.map((crumb, index) => ({
      "@type": "ListItem",
      position: index + 1,
      name: crumb.name,
      item: absoluteUrl(crumb.path),
    })),
  };
}

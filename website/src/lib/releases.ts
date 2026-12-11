/**
 * One fetch of the release history, shared by every island on the page.
 *
 * Several islands want release data — the hero badge, the download menu in the
 * nav, the download grid, the thanks page — and the counts have to come from the
 * whole history: a per-platform total that only counted the newest tag would
 * reset to nearly zero on every release day. The list endpoint answers all of it
 * in a single unauthenticated request, which matters: api.github.com allows 60
 * an hour per IP, and every island firing its own would burn that on one visit.
 */
const REPO_API = "https://api.github.com/repos/BananaFlix-Media/bananaflix";
const LIST = `${REPO_API}/releases?per_page=100`;

export const REPO = "https://github.com/BananaFlix-Media/bananaflix";

export type Asset = {
  name: string;
  browser_download_url: string;
  download_count: number;
  size: number;
  digest?: string;
};

export type Release = {
  tag_name: string;
  draft: boolean;
  prerelease: boolean;
  assets: Asset[];
};

let inflight: Promise<Release[]> | null = null;
let repoInflight: Promise<{ stargazers_count: number } | null> | null = null;

export function getReleases(): Promise<Release[]> {
  if (!inflight) {
    inflight = fetch(LIST)
      .then((r) => (r.ok ? r.json() : Promise.reject(new Error(String(r.status)))))
      .then((rs: Release[]) => (Array.isArray(rs) ? rs.filter((r) => !r.draft) : []));
  }
  return inflight;
}

/** Star count for the nav button. Separate endpoint, still only fetched once. */
export function getRepoMeta(): Promise<{ stargazers_count: number } | null> {
  if (!repoInflight) {
    repoInflight = fetch(REPO_API)
      .then((r) => (r.ok ? r.json() : null))
      .catch(() => null);
  }
  return repoInflight;
}

/** Newest published release — the one the download links should point at. */
export function newest(releases: Release[]): Release | undefined {
  return releases.find((r) => !r.prerelease) ?? releases[0];
}

/** 987 · 4.2k · 31k — a badge, not an accountancy report. */
export function formatCount(n: number): string {
  if (n < 1000) return String(n);
  const k = n / 1000;
  return `${k >= 10 ? Math.round(k) : k.toFixed(1).replace(/\.0$/, "")}k`;
}

/** 84 MB. Worth showing next to a file: it is the difference between "later"
 *  and "now" on a phone or a metered connection. */
export function formatBytes(n: number): string {
  const mb = n / (1024 * 1024);
  if (mb < 1) return `${Math.max(1, Math.round(n / 1024))} KB`;
  return `${mb < 10 ? mb.toFixed(1) : Math.round(mb)} MB`;
}

// ── Platforms ────────────────────────────────────────────────────────────────
// One table, used by the download grid, the download menus in the hero and the
// nav, and the thanks page. They used to disagree about which file was which,
// which is how a tile labelled "Chrome · Firefox" ended up serving the Chrome
// zip to everyone.

export type OsId =
  | "mac"
  | "mac-intel"
  | "linux"
  | "linux-arm64"
  | "windows"
  | "windows-arm64"
  | "android"
  | "android-tv"
  | "firetv"
  | "ios"
  | "tizen"
  | "webos"
  | "roku"
  | "tvos"
  | "raspberry-pi"
  | "chrome"
  | "firefox";

/** One downloadable file. The download section lists all of them; the menus
 *  only ever offer the platform's primary. */
export type FileOption = { label: string; hint: string; needles: string[]; exclude?: string[] };

export type Platform = {
  id: OsId;
  icon: string;
  title: string;
  meta: string;
  /** Short label for the menus — "macOS", not "macOS · Apple silicon". */
  short: string;
  /** Substrings that must ALL appear in an asset name. Ordered: first hit wins,
   *  so a .dmg beats the .app.zip. */
  match: string[][];
  /** Every format this platform ships, in the order a newcomer should try them. */
  files: FileOption[];
  /** Every asset this platform has ever shipped, for the download count. */
  counts: RegExp;
  /** What to do with the file once it lands — shown on the thanks page. */
  next: string[];
};

export const PLATFORMS: Platform[] = [
  {
    id: "mac",
    icon: "🍎",
    title: "macOS",
    short: "macOS",
    meta: "Apple silicon · .dmg",
    match: [["macos-arm64", ".dmg"], ["macos-arm64", ".app.zip"]],
    files: [
      { label: ".dmg", hint: "installer", needles: [".dmg"] },
      { label: ".app.zip", hint: "portable app", needles: ["macos-arm64", ".app.zip"] },
      { label: ".tar.gz", hint: "binary only", needles: ["macos-arm64", ".tar.gz"], exclude: ["sha256"] },
    ],
    counts: /macos|\.dmg/,
    next: [
      "Open the .dmg and drag BananaFlix to Applications.",
      "macOS may call it “damaged” — it is not notarized. Run `sudo xattr -cr /Applications/BananaFlix.app` once, or use the install script, which skips that dialog.",
    ],
  },
  {
    id: "linux",
    icon: "🐧",
    title: "Linux",
    short: "Linux",
    meta: "AppImage · .deb · .rpm · Arch",
    match: [["x86_64", ".appimage"]],
    files: [
      { label: "AppImage", hint: "runs anywhere", needles: ["x86_64", ".appimage"] },
      { label: ".deb", hint: "Debian · Ubuntu", needles: ["amd64", ".deb"], exclude: ["compat"] },
      { label: ".rpm", hint: "Fedora · RHEL", needles: ["x86_64", ".rpm"] },
      { label: ".pkg.tar.zst", hint: "Arch · pacman", needles: ["x86_64", ".pkg.tar.zst"] },
      { label: ".tar.gz", hint: "binary only", needles: ["linux-x86_64", ".tar.gz"], exclude: ["sha256"] },
    ],
    counts: /linux|\.appimage|\.deb|\.rpm|\.pkg\.tar\.zst/,
    next: [
      "Make it executable: `chmod +x BananaFlix-*.AppImage`, then run it.",
      "Wayland needs `SDL_VIDEODRIVER=wayland`; the .deb, .rpm and Arch .pkg.tar.zst are on the releases page, and Arch users can install the release `.pkg.tar.zst` with pacman.",
    ],
  },
  {
    id: "windows",
    icon: "🪟",
    title: "Windows",
    short: "Windows",
    meta: ".msi · alpha",
    match: [["windows-x86_64", ".msi"]],
    files: [
      { label: ".msi", hint: "installer", needles: ["windows-x86_64", ".msi"] },
      { label: ".zip", hint: "portable", needles: ["windows-x86_64", ".zip"] },
    ],
    counts: /windows|\.msi/,
    next: [
      "Run the .msi. SmartScreen will warn — the installer is unsigned.",
      "Windows is alpha: playback and search work, some services are still rough.",
    ],
  },
  {
    id: "mac-intel",
    icon: "🍎",
    title: "macOS Intel",
    short: "macOS Intel",
    meta: "x86_64 · experimental",
    match: [["macos-x86_64", ".dmg"], ["macos-x86_64", ".app.zip"]],
    files: [
      { label: ".dmg", hint: "Intel installer", needles: ["macos-x86_64", ".dmg"] },
      { label: ".app.zip", hint: "portable app", needles: ["macos-x86_64", ".app.zip"] },
    ],
    counts: /macos-x86_64/,
    next: ["Experimental Intel build; verify the SHA-256 and expect Gatekeeper warnings until notarized."],
  },
  {
    id: "linux-arm64",
    icon: "🐧",
    title: "Linux ARM64",
    short: "Linux ARM64",
    meta: ".deb · .rpm · .tar.gz",
    match: [["arm64", ".deb"], ["aarch64", ".rpm"], ["linux-arm64", ".tar.gz"]],
    files: [
      { label: ".deb", hint: "Debian · Ubuntu arm64", needles: ["arm64", ".deb"] },
      { label: ".rpm", hint: "Fedora · RHEL aarch64", needles: ["aarch64", ".rpm"] },
      { label: ".tar.gz", hint: "Raspberry Pi / arm64", needles: ["linux-arm64", ".tar.gz"], exclude: ["sha256"] },
    ],
    counts: /arm64|aarch64/,
    next: ["Use a 64-bit OS. Raspberry Pi hardware validation is documented separately."],
  },
  {
    id: "windows-arm64",
    icon: "🪟",
    title: "Windows ARM64",
    short: "Windows ARM64",
    meta: ".zip · experimental",
    match: [["windows-arm64", ".zip"]],
    files: [{ label: ".zip", hint: "portable ARM64", needles: ["windows-arm64", ".zip"] }],
    counts: /windows-arm64/,
    next: ["Experimental native ARM64 build; validate the DLL closure and device playback before relying on it."],
  },
  {
    id: "android",
    icon: "🤖",
    title: "Android",
    short: "Android",
    meta: "APK · AAB",
    match: [["android.apk"]],
    files: [
      { label: ".apk", hint: "sideload arm64", needles: ["android.apk"] },
      { label: ".aab", hint: "store bundle", needles: ["android.aab"] },
    ],
    counts: /android\.apk|android\.aab/,
    next: ["Allow installs from the chosen file manager only. The CI APK is debug-signed without a release keystore."],
  },
  {
    id: "android-tv",
    icon: "📺",
    title: "Android TV / Google TV",
    short: "Android TV",
    meta: "leanback APK",
    match: [["android-tv", ".apk"]],
    files: [{ label: "TV APK", hint: "leanback launcher", needles: ["android-tv", ".apk"] }],
    counts: /android-tv/,
    next: ["Enable developer mode and install via ADB. Validate D-pad focus and playback on the device."],
  },
  {
    id: "firetv",
    icon: "🔥",
    title: "Amazon Fire TV",
    short: "Fire TV",
    meta: "compatible APK",
    match: [["firetv", ".apk"]],
    files: [{ label: "Fire TV APK", hint: "Fire OS sideload", needles: ["firetv", ".apk"] }],
    counts: /firetv/,
    next: ["Enable apps from unknown sources and install via ADB/Downloader. Amazon store publication is separate."],
  },
  {
    id: "ios",
    icon: "📱",
    title: "iOS / iPadOS",
    short: "iOS",
    meta: "unsigned IPA",
    match: [["ios", ".ipa"]],
    files: [{ label: ".ipa", hint: "sign with your Apple ID", needles: ["ios", ".ipa"] }],
    counts: /\.ipa/,
    next: ["The CI IPA is unsigned. Sign it with AltStore/Sideloadly/Xcode and your own Apple account."],
  },
  {
    id: "tizen",
    icon: "📺",
    title: "Samsung Tizen",
    short: "Tizen",
    meta: ".wgt unsigned",
    match: [["tizen", ".wgt"]],
    files: [{ label: ".wgt", hint: "Tizen package", needles: ["tizen", ".wgt"] }],
    counts: /tizen.*\.wgt/,
    next: ["Sign with a Samsung developer certificate before installing on a TV."],
  },
  {
    id: "webos",
    icon: "📺",
    title: "LG webOS",
    short: "webOS",
    meta: ".ipk unsigned",
    match: [["webos", ".ipk"]],
    files: [{ label: ".ipk", hint: "webOS package", needles: ["webos", ".ipk"] }],
    counts: /webos.*\.ipk/,
    next: ["Sign with an LG developer certificate and install with the webOS CLI."],
  },
  {
    id: "roku",
    icon: "📺",
    title: "Roku",
    short: "Roku",
    meta: "channel zip",
    match: [["roku", ".zip"]],
    files: [{ label: ".zip", hint: "sideload channel", needles: ["roku", ".zip"] }],
    counts: /roku.*\.zip/,
    next: ["Enable developer mode on Roku and upload the zip from the development panel."],
  },
  {
    id: "tvos",
    icon: "📺",
    title: "Apple tvOS",
    short: "tvOS",
    meta: "unsigned app zip",
    match: [["tvos", ".zip"]],
    files: [{ label: ".zip", hint: "unsigned app", needles: ["tvos", ".zip"] }],
    counts: /tvos.*\.zip/,
    next: ["Sign with Apple provisioning before installing on Apple TV."],
  },
  {
    id: "raspberry-pi",
    icon: "🍓",
    title: "Raspberry Pi",
    short: "Raspberry Pi",
    meta: "arm64 Linux",
    match: [["linux-arm64", ".tar.gz"]],
    files: [{ label: ".tar.gz", hint: "64-bit Raspberry Pi OS", needles: ["linux-arm64", ".tar.gz"] }],
    counts: /linux-arm64/,
    next: ["Use Raspberry Pi OS 64-bit and validate graphics acceleration on your model."],
  },
  {
    id: "chrome",
    icon: "🧩",
    title: "BananaFlix Connect",
    short: "Extension (Chrome · Edge)",
    meta: "Chrome · Edge",
    match: [["bananaflix-connect", "chrome"]],
    files: [{ label: "chrome.zip", hint: "load unpacked", needles: ["bananaflix-connect", "chrome"] }],
    counts: /bananaflix-connect.*chrome/,
    next: [
      "Unzip it, open `chrome://extensions`, turn on Developer mode, then “Load unpacked”.",
      "BananaFlix has to be running — the extension talks to it on port 41595.",
    ],
  },
  {
    id: "firefox",
    icon: "🦊",
    title: "BananaFlix Connect",
    short: "Extension (Firefox)",
    meta: "Firefox",
    match: [["bananaflix-connect", "firefox"]],
    files: [{ label: "firefox.zip", hint: "temporary add-on", needles: ["bananaflix-connect", "firefox"] }],
    counts: /bananaflix-connect.*firefox/,
    next: [
      "Open `about:debugging` › This Firefox › Load Temporary Add-on, and pick the zip.",
      "BananaFlix has to be running — the extension talks to it on port 41595.",
    ],
  },
];

export function platform(id: string | null): Platform | undefined {
  return PLATFORMS.find((p) => p.id === id);
}

/** The newest release's asset for a platform, or null if none matches. */
export function assetFor(releases: Release[], p: Platform): string | null {
  const assets = (newest(releases)?.assets ?? []).filter((a) => !/\.(sha256|sha1|sig)$/i.test(a.name));
  for (const needles of p.match) {
    const hit = assets.find((a) => needles.every((n) => a.name.toLowerCase().includes(n)));
    if (hit) return hit.browser_download_url;
  }
  return null;
}

/** The newest release's asset matching one file option, with its size. */
export function fileFor(releases: Release[], f: FileOption): Asset | null {
  const assets = newest(releases)?.assets ?? [];
  return assets.find((a) => {
    const name = a.name.toLowerCase();
    if (/\.(sha256|sha1|sig)$/.test(name)) return false;
    if (f.exclude?.some((n) => name.includes(n.toLowerCase()))) return false;
    return f.needles.every((n) => name.includes(n));
  }) ?? null;
}

/** A named asset from the newest release — SHA256SUMS.txt, say. */
export function namedAsset(releases: Release[], needle: string): Asset | null {
  const assets = newest(releases)?.assets ?? [];
  return assets.find((a) => a.name.toLowerCase().includes(needle)) ?? null;
}

/** Downloads to date for a platform, summed across every release. */
export function countFor(releases: Release[], p: Platform): number {
  return releases
    .flatMap((r) => r.assets ?? [])
    .filter((a) => p.counts.test(a.name.toLowerCase()))
    .reduce((n, a) => n + (a.download_count || 0), 0);
}

/** The visitor's platform, so the button can name it. */
export function detectOs(): OsId | null {
  if (typeof navigator === "undefined") return null;
  const ua = navigator.userAgent;
  if (/Mac/i.test(ua)) return "mac";
  if (/Win/i.test(ua)) return "windows";
  if (/Linux|X11|Android|CrOS/i.test(ua)) return "linux";
  return null;
}

/**
 * Send the browser to the file, then to the thank-you page.
 *
 * The anchor keeps a real asset URL in its href — people copy those, and it has
 * to survive JavaScript being off. The click handler lets the download start and
 * only then navigates, so the page change never cancels the transfer.
 */
export function startDownload(e: { preventDefault: () => void }, href: string, os: OsId) {
  if (!href) return; // no resolved asset: let the href (the releases page) win
  e.preventDefault();
  const a = document.createElement("a");
  a.href = href;
  a.download = "";
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => {
    window.location.href = `${import.meta.env.BASE_URL}thanks?os=${os}`;
  }, 700);
}

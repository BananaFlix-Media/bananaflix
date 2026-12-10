/**
 * BananaFlix Connect — background service worker.
 *
 * The SINGLE place that talks to the local BananaFlix JSON API. The content script and
 * the side panel send messages here; this worker owns the bearer token and does
 * the fetch. Because the worker holds `host_permissions` for 127.0.0.1/localhost,
 * these requests are NOT subject to page CORS, so no server-side CORS change is
 * needed (BananaFlix already sets permissive headers anyway).
 *
 * It exposes BananaFlix's full remote surface — send/sources, unified search, the whole
 * transport, queue, downloads, cast and watch-party. The action → endpoint map is
 * `BananaFlixAction` in shared.ts; server side is src/services/remote.zig.
 */

import {
  baseUrl,
  getSettings,
  type Detection,
  type BananaFlixFramework,
  type BananaFlixRequest,
  type BananaFlixResponse,
} from "./shared";
import { handleBrowserMessage, type BrowserMessage } from "./browser_link";

// ── Core: talk to BananaFlix ──────────────────────────────────────────────────────

async function bananaflixFetch(
  path: string,
  method: "GET" | "POST",
): Promise<BananaFlixResponse> {
  const s = await getSettings();
  if (!s.token) {
    // Actionable, not just true: the panel and the toast turn this into a
    // button that opens setup. "No API token set" left people hunting through
    // a config directory for a file they had no reason to know about.
    const r: BananaFlixResponse = {
      ok: false,
      error: "Not connected to BananaFlix yet — open Setup to connect.",
      needsSetup: true,
    };
    noteResponse(r, path);
    return r;
  }
  const url = `${baseUrl(s)}${path}`;
  let out: BananaFlixResponse;
  try {
    const res = await fetch(url, {
      method,
      headers: { Authorization: `Bearer ${s.token}` },
    });
    let data: unknown = undefined;
    const text = await res.text();
    try {
      data = text ? JSON.parse(text) : undefined;
    } catch {
      data = text;
    }
    out =
      res.status === 401
        ? { ok: false, status: 401, error: "Sign-in expired — connect again in Settings." }
        : { ok: res.ok, status: res.status, data };
  } catch {
    out = {
      ok: false,
      error:
        "BananaFlix is not reachable. Is the desktop app running with the Web Remote enabled?",
    };
  }
  // Every call already learned whether BananaFlix is there; the toolbar icon reads
  // that rather than running a poll of its own.
  noteResponse(out, path);
  return out;
}

const enc = encodeURIComponent;

// ── Setup: the three calls that run BEFORE there is a token ─────────────────
//
// Every one of these is unauthenticated server-side (remote.zig serves /health
// and /api/auth/* before the Bearer gate, because a browser has no other way to
// obtain a token), and every one takes an explicit host/port — setup happens
// before anything is saved, so it cannot read the settings.
//
// This is what replaced "find api.token in ~/.config/bananaflix and paste it": the
// extension finds the running BananaFlix itself, and the user signs in with the
// account they already made in the app.

async function setupFetch(
  host: string,
  port: number,
  path: string,
  method: "GET" | "POST",
  body?: Record<string, string>,
  setupToken?: string,
): Promise<BananaFlixResponse> {
  const url = `http://${host}:${port}${path}`;
  const init: RequestInit = { method };
  if (body) {
    // Credentials go in the body, never the query string — a URL lands in
    // access logs and history. Same rule the web UI follows.
    init.body = new URLSearchParams(body).toString();
    init.headers = {
      "Content-Type": "application/x-www-form-urlencoded",
      ...(setupToken ? { "X-BananaFlix-Setup-Token": setupToken } : {}),
    };
  }
  try {
    // A wrong host would otherwise hang until the browser gives up.
    const res = await fetch(url, { ...init, signal: AbortSignal.timeout(4000) });
    const text = await res.text();
    let data: unknown = undefined;
    try {
      data = text ? JSON.parse(text) : undefined;
    } catch {
      data = text;
    }
    return { ok: res.ok, status: res.status, data };
  } catch {
    return { ok: false, error: `No BananaFlix answering on ${host}:${port}.` };
  }
}

/** Route a high-level action to the right BananaFlix endpoint. */
async function sendToBananaFlix(req: BananaFlixRequest): Promise<BananaFlixResponse> {
  // Setup actions first: they must NOT go through bananaflixFetch, which requires the
  // very token they exist to obtain.
  switch (req.action) {
    case "probe":
      return setupFetch(req.host ?? "127.0.0.1", req.port ?? 41595, "/health", "GET");
    case "authStatus":
      return setupFetch(req.host ?? "127.0.0.1", req.port ?? 41595, "/api/auth/status", "GET");
    case "login":
    case "register":
      return setupFetch(
        req.host ?? "127.0.0.1",
        req.port ?? 41595,
        req.action === "login" ? "/api/auth/login" : "/api/auth/register",
        "POST",
        { username: req.username ?? "", password: req.password ?? "" },
        req.action === "register" ? req.setupToken : undefined,
      );
    default:
      break;
  }
  switch (req.action) {
    case "open": {
      const parts = [`url=${enc(req.url ?? "")}`];
      if (req.title) parts.push(`title=${enc(req.title)}`);
      if (req.art) parts.push(`art=${enc(req.art)}`);
      if (req.subtitle) parts.push(`subtitle=${enc(req.subtitle)}`);
      return bananaflixFetch(`/api/open?${parts.join("&")}`, "POST");
    }
    case "download":
      return bananaflixFetch(`/api/download/url?url=${enc(req.url ?? "")}`, "POST");
    case "search":
      return bananaflixFetch(`/api/search?q=${enc(req.query ?? "")}`, "GET");
    case "status":
      return bananaflixFetch(`/api/status`, "GET");
    case "ingest": {
      const parts = [
        `type=${enc(req.ingestType ?? "media")}`,
        `url=${enc(req.url ?? "")}`,
      ];
      if (req.title) parts.push(`title=${enc(req.title)}`);
      if (req.art) parts.push(`art=${enc(req.art)}`);
      if (req.subtitle) parts.push(`subtitle=${enc(req.subtitle)}`);
      return bananaflixFetch(`/api/ingest?${parts.join("&")}`, "POST");
    }
    case "addSource":
      return bananaflixFetch(
        `/api/source/add?framework=${enc(req.framework ?? "")}&base=${enc(req.base ?? "")}`,
        "POST",
      );
    case "playpause":
      return bananaflixFetch(`/api/playpause`, "POST");
    case "seek":
      return bananaflixFetch(`/api/seek_pct?v=${enc(String(Math.round(req.value ?? 0)))}`, "POST");
    case "volume":
      return bananaflixFetch(`/api/volume?v=${enc(String(Math.round(req.value ?? 0)))}`, "POST");
    case "nextAudio":
      return bananaflixFetch(`/api/next_audio`, "POST");
    case "nextSub":
      return bananaflixFetch(`/api/next_sub`, "POST");
    case "load":
      return bananaflixFetch(`/api/load?url=${enc(req.url ?? "")}`, "POST");
    // ── Transport (extra) ──
    case "seekFwd":
      return bananaflixFetch(`/api/fwd`, "POST");
    case "seekBack":
      return bananaflixFetch(`/api/back`, "POST");
    case "volUp":
      return bananaflixFetch(`/api/vol_up`, "POST");
    case "volDown":
      return bananaflixFetch(`/api/vol_down`, "POST");
    case "mute":
      return bananaflixFetch(`/api/mute`, "POST");
    case "fullscreen":
      return bananaflixFetch(`/api/fullscreen`, "POST");
    case "flip":
      return bananaflixFetch(`/api/flip`, "POST");
    case "rotate":
      return bananaflixFetch(`/api/rotate`, "POST");
    // ── Search / discovery ──
    case "unifiedSearch":
      return bananaflixFetch(`/api/unified_search?q=${enc(req.query ?? "")}`, "GET");
    case "recommendations":
      return bananaflixFetch(`/api/recommendations`, "GET");
    // ── Queue ──
    case "queueList":
      return bananaflixFetch(`/api/queue`, "GET");
    case "queueMove":
      return bananaflixFetch(
        `/api/queue/move?idx=${enc(String(req.idx ?? 0))}&dir=${enc(req.moveDir ?? "down")}`,
        "POST",
      );
    // ── Downloads ──
    case "downloadsList":
      return bananaflixFetch(`/api/downloads?dir=${enc(req.subdir ?? "")}`, "GET");
    case "downloadsPlay":
      return bananaflixFetch(`/api/downloads/play?file=${enc(req.file ?? "")}`, "POST");
    // ── Torrents ──
    // A magnet sent from the browser used to vanish into the app: the panel
    // reported "Sent ✓" and then had nothing to say about whether it was
    // downloading, stalled, or seedless.
    case "torrents":
      return bananaflixFetch(`/api/torrents`, "GET");
    // ── Library / history ──
    case "history":
      return bananaflixFetch(`/api/history`, "GET");
    // ── Cast / watch-party ──
    case "castDevices":
      return bananaflixFetch(`/api/cast/devices`, "GET");
    case "castStart":
      return bananaflixFetch(
        `/api/cast/start${req.device ? `?device=${enc(req.device)}` : ""}`,
        "POST",
      );
    case "castStop":
      return bananaflixFetch(`/api/cast/stop`, "POST");
    case "partyHost":
      return bananaflixFetch(`/api/party/host`, "POST");
    case "partyJoin":
      return bananaflixFetch(`/api/party/join?ip=${enc(req.ip ?? "")}`, "POST");
    case "partyLeave":
      return bananaflixFetch(`/api/party/leave`, "POST");
    case "partyStatus":
      return bananaflixFetch(`/api/party/status`, "GET");
    default:
      return { ok: false, error: `Unknown action: ${(req as BananaFlixRequest).action}` };
  }
}

// ── Connection state on the toolbar icon ────────────────────────────────────
//
// The icon looked identical whether BananaFlix was running, unreachable, or had never
// been set up — you found out by clicking something and watching it fail. It
// now carries the answer: full-colour mark when an BananaFlix is connected, greyed
// when not, with the reason in the tooltip.
//
// State is refreshed from traffic that was happening anyway (every call through
// bananaflixFetch already learns whether BananaFlix answered) plus a one-minute alarm for
// when nothing else is going on. No extra polling loop.

type ConnState = "playing" | "connected" | "offline" | "unconfigured";

const ICON_ON = {
  16: "images/icon-16.png",
  32: "images/icon-32.png",
  48: "images/icon-48.png",
  128: "images/icon-128.png",
};
const ICON_OFF = {
  16: "images/icon-16-off.png",
  32: "images/icon-32-off.png",
  48: "images/icon-48-off.png",
  128: "images/icon-128-off.png",
};

let lastState: ConnState | null = null;
let lastTitle = "";

function applyState(state: ConnState, nowPlaying: string): void {
  if (state === lastState && nowPlaying === lastTitle) return;
  lastState = state;
  lastTitle = nowPlaying;
  const on = state === "playing" || state === "connected";
  try {
    chrome.action.setIcon({ path: on ? ICON_ON : ICON_OFF });
    // The badge carries what the icon cannot: playing vs merely connected, and
    // "you have not set this up" vs "it is not running" — two different
    // problems with two different fixes.
    chrome.action.setBadgeText({ text: state === "playing" ? "▶" : state === "unconfigured" ? "!" : "" });
    chrome.action.setBadgeBackgroundColor({
      color: state === "unconfigured" ? "#d9822b" : "#6b4bd6",
    });
    chrome.action.setTitle({
      title:
        state === "playing"
          ? `BananaFlix — ${nowPlaying}`
          : state === "connected"
            ? "BananaFlix — connected, nothing playing"
            : state === "unconfigured"
              ? "BananaFlix Connect — not set up yet. Click to connect."
              : "BananaFlix — not reachable. Is the app running?",
    });
  } catch {
    // action API unavailable (very old Firefox) — the panel still works.
  }
}

/** Derive the state from a response the worker already had in its hands. */
function noteResponse(res: BananaFlixResponse, path: string): void {
  if (res.needsSetup) return applyState("unconfigured", "");
  if (!res.ok && !res.status) return applyState("offline", "");
  if (res.status === 401) return applyState("unconfigured", "");
  if (!res.ok) return; // a 404/500 from one endpoint says nothing about the rest
  if (path !== "/api/status") return applyState("connected", lastTitle);
  const st = res.data as { title?: string; paused?: boolean } | undefined;
  const title = st?.title && st.title !== "No media" ? st.title : "";
  applyState(title && !st?.paused ? "playing" : "connected", title);
}

/** Heartbeat for when nothing else is talking to BananaFlix. */
async function refreshConnection(): Promise<void> {
  await sendToBananaFlix({ kind: "bananaflix", action: "status" });
}

chrome.alarms?.create("bananaflix-connection", { periodInMinutes: 1 });
chrome.alarms?.onAlarm.addListener((a) => {
  if (a.name === "bananaflix-connection") refreshConnection();
});

// ── Notifications ───────────────────────────────────────────────────────────

/** Notifications whose click should open setup rather than do nothing. */
const setupNotifications = new Set<string>();

function notify(title: string, message: string, opensSetup = false): void {
  try {
    chrome.notifications.create(
      {
        type: "basic",
        iconUrl: chrome.runtime.getURL("images/icon-128.png"),
        title,
        message,
      },
      (id) => {
        if (opensSetup && id) setupNotifications.add(id);
      },
    );
  } catch {
    // notifications unavailable — non-fatal
  }
}

// A failure caused by "never set up" is the one toast that has an obvious next
// step; make the toast itself the way to take it.
chrome.notifications?.onClicked.addListener((id) => {
  if (!setupNotifications.delete(id)) return;
  chrome.runtime.openOptionsPage();
  chrome.notifications.clear(id);
});

async function runAndNotify(label: string, req: BananaFlixRequest): Promise<BananaFlixResponse> {
  const res = await sendToBananaFlix(req);
  if (res.ok) notify("BananaFlix", `${label} ✓`);
  else if (res.needsSetup) notify("BananaFlix Connect", "Not connected yet — click to set it up.", true);
  else notify("BananaFlix", `${label} failed: ${res.error ?? res.status ?? "error"}`);
  return res;
}

// ── Side panel (Chrome) / sidebar (Firefox) ─────────────────────────────────
// Clicking the toolbar icon opens the persistent panel. Chrome needs an explicit
// opt-in; Firefox opens `sidebar_action` on click natively, so we feature-check.

function enableSidePanelOnActionClick(): void {
  const sp = (chrome as unknown as { sidePanel?: { setPanelBehavior?: (o: { openPanelOnActionClick: boolean }) => Promise<void> } }).sidePanel;
  if (sp?.setPanelBehavior) {
    sp.setPanelBehavior({ openPanelOnActionClick: true }).catch(() => {});
  }
}

// ── Content-script detection helper ─────────────────────────────────────────

async function detectTab(tabId: number): Promise<Detection | null> {
  try {
    return (await chrome.tabs.sendMessage(tabId, { kind: "detect" })) as Detection | null;
  } catch {
    return null;
  }
}

// ── Context menus ───────────────────────────────────────────────────────────

const MENU = {
  linkPlay: "bananaflix-link-play",
  linkDownload: "bananaflix-link-download",
  linkQueue: "bananaflix-link-queue",
  selectionSearch: "bananaflix-selection-search",
  pageSmart: "bananaflix-page-smart", // context-aware: Read/Play/etc. based on detection
  pageAddSource: "bananaflix-page-add-source",
  pageRead: "bananaflix-page-read",
} as const;

function buildContextMenus(): void {
  chrome.contextMenus.removeAll(() => {
    chrome.contextMenus.create({
      id: MENU.linkPlay,
      title: "▶ Play in BananaFlix",
      contexts: ["link", "video", "audio", "image"],
    });
    chrome.contextMenus.create({
      id: MENU.linkDownload,
      title: "⬇ Download with BananaFlix",
      contexts: ["link", "video", "audio", "image"],
    });
    chrome.contextMenus.create({
      id: MENU.linkQueue,
      title: "＋ Queue in BananaFlix",
      contexts: ["link", "video", "audio"],
    });
    chrome.contextMenus.create({
      id: MENU.selectionSearch,
      title: 'Search "%s" in BananaFlix',
      contexts: ["selection"],
    });
    chrome.contextMenus.create({
      id: MENU.pageSmart,
      title: "Send this page to BananaFlix",
      contexts: ["page", "frame"],
    });
    chrome.contextMenus.create({
      id: MENU.pageAddSource,
      title: "Add this site as an BananaFlix source",
      contexts: ["page", "frame"],
    });
    chrome.contextMenus.create({
      id: MENU.pageRead,
      title: "📖 Read in BananaFlix",
      contexts: ["page", "frame"],
    });
  });
}

chrome.runtime.onInstalled.addListener((details) => {
  buildContextMenus();
  enableSidePanelOnActionClick();
  // Open setup the moment the extension is installed. Every other entry point
  // (toolbar icon, context menu, shortcut) fails with "not connected" until a
  // token exists, and nothing previously told the user where to fix that.
  if (details.reason === "install") {
    chrome.runtime.openOptionsPage().catch?.(() => {});
  }
});
chrome.runtime.onStartup.addListener(() => {
  buildContextMenus();
  enableSidePanelOnActionClick();
  refreshConnection();
});
// Also run at worker load so behavior is set even without an install/startup event.
enableSidePanelOnActionClick();
// The worker is torn down and respawned constantly in MV3; each spawn re-states
// the icon, otherwise it reverts to the manifest default and claims "connected"
// while BananaFlix is down.
refreshConnection();

/** Label a smart send by the detected page type so the toast reads naturally. */
function smartLabel(d: Detection): string {
  switch (d.pageType) {
    case "manga":
      return "Read chapter in BananaFlix";
    case "novel":
      return "Read chapter in BananaFlix";
    case "anime":
      return "Play episode in BananaFlix";
    case "video":
    case "media":
      return "Play in BananaFlix";
    case "magnet":
      return "Send torrent to BananaFlix";
    default:
      return "Send to BananaFlix";
  }
}

chrome.contextMenus.onClicked.addListener(async (info, tab) => {
  const linkTarget = info.linkUrl || info.srcUrl || info.pageUrl || tab?.url || "";
  switch (info.menuItemId) {
    case MENU.linkPlay:
      await runAndNotify("Play", { kind: "bananaflix", action: "open", url: linkTarget });
      break;
    case MENU.linkDownload:
      await runAndNotify("Download", { kind: "bananaflix", action: "download", url: linkTarget });
      break;
    case MENU.linkQueue:
      await runAndNotify("Queue", {
        kind: "bananaflix",
        action: "ingest",
        ingestType: "queue",
        url: linkTarget,
      });
      break;
    case MENU.selectionSearch:
      await runAndNotify("Search", {
        kind: "bananaflix",
        action: "search",
        query: info.selectionText ?? "",
      });
      break;
    case MENU.pageSmart: {
      const d = tab?.id ? await detectTab(tab.id) : null;
      if (!d) {
        await runAndNotify("Send", { kind: "bananaflix", action: "open", url: linkTarget });
        break;
      }
      await runAndNotify(smartLabel(d), {
        kind: "bananaflix",
        action: "ingest",
        ingestType: d.pageType,
        url: d.url || linkTarget,
        title: d.title,
        art: d.art,
        subtitle: d.subtitle,
      });
      break;
    }
    case MENU.pageAddSource: {
      const d = tab?.id ? await detectTab(tab.id) : null;
      if (!d || !d.framework) {
        notify("BananaFlix", "No manga/novel source framework detected on this site.");
        break;
      }
      await addSourceAndNotify(d);
      break;
    }
    case MENU.pageRead:
      await runAndNotify("Read", {
        kind: "bananaflix",
        action: "ingest",
        ingestType: "article",
        url: linkTarget,
      });
      break;
    default:
      break;
  }
});

async function addSourceAndNotify(d: Detection): Promise<BananaFlixResponse> {
  if (!d.framework) return { ok: false, error: "no framework" };
  const res = await sendToBananaFlix({
    kind: "bananaflix",
    action: "addSource",
    framework: d.framework as BananaFlixFramework,
    base: d.origin,
  });
  if (res.ok) notify("BananaFlix", `Added ${d.siteName} — now searchable in BananaFlix's Comics/Novels`);
  else notify("BananaFlix", `Add source failed: ${res.error ?? res.status ?? "error"}`);
  return res;
}

// ── Keyboard shortcuts ──────────────────────────────────────────────────────
// Alt+Shift+O sends whatever page you are on; Alt+Shift+P is a play/pause that
// works without leaving the page you are reading. Both are re-bindable at
// chrome://extensions/shortcuts.

chrome.commands?.onCommand.addListener(async (command) => {
  if (command === "bananaflix-playpause") {
    await runAndNotify("Play/pause", { kind: "bananaflix", action: "playpause" });
    return;
  }
  if (command !== "bananaflix-send-page") return;
  const [tab] = await chrome.tabs.query({ active: true, currentWindow: true });
  const d = tab?.id ? await detectTab(tab.id) : null;
  if (!d) {
    await runAndNotify("Send", { kind: "bananaflix", action: "open", url: tab?.url ?? "" });
    return;
  }
  await runAndNotify(smartLabel(d), {
    kind: "bananaflix",
    action: "ingest",
    ingestType: d.pageType,
    url: d.url || tab?.url || "",
    title: d.title,
    art: d.art,
    subtitle: d.subtitle,
  });
});

// ── Messages from content script / side panel ───────────────────────────────

chrome.runtime.onMessage.addListener((msg, _sender, sendResponse) => {
  // Browser link: pairing, the media sniffer's lists, Play/Queue of a detected
  // stream. Uses its own credential (browser_link.ts), not the token above.
  if (msg && msg.kind === "browser") {
    handleBrowserMessage(msg as BrowserMessage).then(sendResponse);
    return true;
  }
  if (msg && msg.kind === "bananaflix") {
    sendToBananaFlix(msg as BananaFlixRequest).then((res) => {
      if (msg.notify) {
        if (res.ok) notify("BananaFlix", `${msg.label ?? "Sent"} ✓`);
        else notify("BananaFlix", `${msg.label ?? "Action"} failed: ${res.error ?? "error"}`);
      }
      sendResponse(res);
    });
    return true; // keep the message channel open for the async response
  }
  return false;
});

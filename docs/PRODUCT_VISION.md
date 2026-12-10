# Product vision

BananaFlix is the single place where a person's media life fits together.

## The problem

Viewers and readers juggle a video player, a music app, a podcast app, an
audiobook app, an e-book reader, a manga reader, IPTV playlists, personal
servers, subscriptions and local folders. Search is fragmented, history is
scattered, and each app has a different idea of a profile.

## The product

One native application with a unified catalogue and library, but media-appropriate
experiences:

- **Watch** — films, series, anime, documentaries, live TV, authorized online
  video and personal files. A player built around libmpv, subtitles, casting and
  watch parties.
- **Listen** — music libraries, radio, podcasts and audiobooks. Queues, sleep
  timers, progress and background audio where the platform allows it.
- **Read** — EPUB/PDF books, novels, manga and comics. Dedicated readers with
  right-to-left and continuous modes, bookmarks and progress.
- **Connect** — local folders, network shares, Audiobookshelf, Kavita, Komga,
  Jellyfin, Plex and OPDS catalogues.

## Identity

The official identity is a fun, cinematic banana: 3D glasses, a red cinema chair,
popcorn, a drink, and a blue/purple neon ring. Yellow is the signature colour;
red is the accent; electric blue and violet carry the technology layer. The UI is
dark by default, with a light theme and several dark presets.

The mascot is a character, not a logo substitution. The icon and mascot are
preserved byte-for-byte in `assets/brand/` and are never replaced by generated
art.

## Difference

1. Local-first without a mandatory server or account.
2. Universal search and library, not a single-media player.
3. Documented, permissioned extension model with signed repositories.
4. A real API and SDK for automation and community sources.
5. Native performance: Zig, dvui, libmpv and libtorrent rather than an Electron shell.
6. Honest engineering: the project states what is implemented, tested and validated.

## Long-term horizon

Every media category in scope should eventually be first-class, on every platform
where the experience can be validated. Expansion happens in vertical slices with
tests and acceptance criteria, never as empty modules.

# Privacy policy (technical)

BananaFlix is local-first. The default installation does not require a
BananaFlix account, does not send telemetry to the project, and does not upload
media files.

## Data stored locally

- Configuration and profiles.
- Library paths, watch/read history, progress, favourites and lists.
- Cached metadata and artwork.
- Credentials for services the user connects, stored in the app's local storage
  or credential store.
- Logs, with credentials redacted.

Location: `~/.config/bananaflix/`, `~/.cache/bananaflix/` and the platform
equivalents. The API token is owner-readable.

## Network requests

Requests occur only when needed for a user action or an enabled feature:

- Metadata providers (for example TMDB) when the user configures or requests it.
- User-configured sources, servers and repositories.
- Update checks against the official release channel.
- Optional AI/model downloads requested by the user.

The app ships no hidden analytics endpoint. Third-party services receive the
request data required by their APIs and are governed by their own policies.

## User controls

- Disable update checks.
- Remove sources/plugins and their data.
- Delete local history and configuration.
- Keep LAN remote disabled (default).
- Decline optional model downloads.
- Export/import supported data where the core provides it.

## Telemetry

There is no BananaFlix telemetry in this release. If telemetry is ever added, it
must be opt-in, documented here and disabled by default.

## Children and profiles

Profiles and kid mode are local. They are not a substitute for platform parental
controls. The app does not verify age or identity.

## Contact

Privacy questions: open a discussion in the official repository without
including personal data, or contact the owner through GitHub.

# Platform strategy

## Principle

One product, one shared core, platform-appropriate clients. Shared business
rules stay in Zig services and the local API; clients do not reimplement search,
library, playback or profile policy.

## Tiers

| Tier | Targets | Client technology | State |
| --- | --- | --- | --- |
| Native desktop | Linux, Windows, macOS | Zig + dvui + libmpv | Build config inherited; validation pending |
| Native mobile | Android, iOS/iPadOS | Zig core + SDL host + platform UI bridge | Preview code inherited |
| TV | Android TV, Google TV, Fire TV | Android host with D-pad-first UI | Partial inherited preview; validation pending |
| Other TV | Tizen, webOS, tvOS, Roku | Platform-specific clients | Not implemented |
| Server | Headless Linux, Docker | Same binary, compile-time entry | Implemented upstream; rebranded |
| Web | Browser companion | HTML/CSS/JS served by the host | Implemented |

## Rules

1. A platform is only advertised after install, launch, navigation, playback and
   exit pass on a real device or clean VM.
2. TV clients require D-pad focus, visible focus, overscan-safe margins and
   readable type at distance. A scaled phone UI is not a TV experience.
3. Mobile background audio and file access follow each OS's rules.
4. Desktop and mobile use the same local API contracts.
5. Platform blockers are recorded in `docs/quality/PLATFORM_MATRIX.md`.

## External requirements

Apple signing/notarization, Android release keystore, Samsung/LG/Roku developer
accounts and physical devices are owner-controlled. They are not simulated.

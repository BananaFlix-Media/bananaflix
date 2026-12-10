# BananaFlix for Roku

SceneGraph client for a BananaFlix host on the same network.

1. Build: `./build.sh` (unsigned zip).
2. Sideload with the Roku developer dashboard, or sign it with your Roku
   developer key for channel-store distribution.
3. Enter the host address and API token from Settings → Web UI.

The client uses `/api/v1/meta`, `/api/v1/library`, `/api/v1/catalog/home` and
`/api/v1/catalog/search`, and plays direct stream URLs or `/api/stream` paths.
It does not bundle media and does not bypass host authentication. Hardware
validation and store signing are external blockers.

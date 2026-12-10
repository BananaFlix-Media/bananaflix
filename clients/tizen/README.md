# BananaFlix for Samsung Tizen

Thin TV client that loads the BananaFlix host's TV-mode web companion. Build an
unsigned `.wgt` with `./build.sh`; install on a developer-mode TV or sign with a
Samsung author certificate for store distribution.

Requires the host to be reachable from the TV. The setup screen stores the host
address locally and verifies `/api/v1/meta` when a token is provided.

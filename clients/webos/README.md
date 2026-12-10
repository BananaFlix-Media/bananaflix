# BananaFlix for LG webOS

Thin TV client that loads the BananaFlix host's TV-mode web companion. Build an
unsigned `.ipk` with `./build.sh`; install with the webOS CLI in developer mode
or sign with an LG developer certificate for store distribution.

Requires the host to be reachable from the TV. The setup screen stores the host
address locally and verifies `/api/v1/meta` when a token is provided.

# Desenvolvimento

## Pré-requisitos

- Zig **0.17.0** (veja `mise.toml`).
- Linux: SDL2, libmpv, libtorrent-rasterbar, SQLite, X11/Xext, PulseAudio, WebP,
  FFmpeg e ferramentas de build.
- macOS: Xcode CLI, Homebrew e scripts em `scripts/install-macos-*.sh`.
- Windows: MSYS2 MINGW64/CLANGARM64 com as dependências listadas nos workflows.
- Python 3.10+ para SDK/testes; Node 22 para a extensão; XcodeGen para tvOS/iOS.

## Primeiro build

```sh
git clone https://github.com/BananaFlix-Media/bananaflix.git
cd bananaflix
mise install
zig build -Doptimize=ReleaseFast
zig build test
```

Para servidor sem GUI:

```sh
zig build -Dheadless=true
```

## Estrutura

- `src/` — aplicativo Zig, UI, serviços, player, persistência.
- `engines/` — motores de busca/fontes em Python.
- `mobile/` — Android e iOS bridges.
- `clients/` — Tizen, webOS, Roku, tvOS e shell TV.
- `extension/` — extensão BananaFlix Connect.
- `sdk/python/` — SDK `bfx`.
- `registry/` — schemas, políticas e índice.
- `packaging/` — DEB/RPM/AppImage/MSI/AUR/Homebrew.
- `tests/` — suíte de features, testes nativos e fixtures.
- `docs/` — documentação institucional/técnica.

## Convenções

- Código e comentários técnicos podem permanecer em inglês; UI e documentação de
  usuário são localizáveis.
- Não renomeie símbolos do núcleo OpalPlayer sem necessidade; preserve ABI e
  atribuição.
- Toda alteração de comportamento precisa de teste.
- Não use `git push --force`, `git reset --hard` ou `git clean -fd` neste projeto.

## Links

- [Build detalhado](BUILD.md)
- [Testes](TESTING.md)
- [GitHub Actions](GITHUB_ACTIONS.md)
- [Release](RELEASE.md)
- [Contribuição](../../CONTRIBUTING.md)

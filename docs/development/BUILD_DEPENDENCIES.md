# Dependências de build

## Núcleo

| Dependência | Versão/estratégia | Uso |
| --- | --- | --- |
| Zig | 0.17.0 (pin) | compilador |
| dvui | pin em `build.zig.zon` | UI |
| Ghostty VT | pin | terminal |
| libmpv | 0.34+ | reprodução |
| libtorrent-rasterbar | 2.0.22+ | torrents |
| SQLite | sistema | persistência |
| SDL2/SDL3 | sistema/pacote | janela/input |
| WebP | sistema/estático | imagens |
| FFmpeg/libass | sistema | mídia/legendas |
| ONNX Runtime | opcional | OCR/AI |
| Python 3.10+ | runtime | engines/SDK |
| Node 22 | website/extensão | web tooling |
| XcodeGen/Xcode | macOS/iOS/tvOS | projetos Apple |
| Android SDK/NDK | 27.1.12297006 | Android |
| WiX 3 | Windows | MSI |

## Observações

- Windows ARM64 usa MSYS2 CLANGARM64; OCR fica desabilitado por padrão.
- Android é arm64-v8a; armv7/x86_64 não são suportados pela composição atual.
- Flatpak está fora do escopo.
- Versões exatas dos runners estão nos workflows; não confie em versões
  flutuantes do host.

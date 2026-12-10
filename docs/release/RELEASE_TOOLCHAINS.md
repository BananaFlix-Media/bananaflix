# Toolchains de release

| Alvo | Runner | Toolchain | Estado |
| --- | --- | --- | --- |
| Linux x86_64 | ubuntu-24.04 | Zig 0.17, GCC, nfpm, AppImage tooling | workflow |
| Linux arm64 | ubuntu-24.04-arm | Zig 0.17, nfpm arm64 | validado em CI |
| Windows x86_64 | windows-2022 + MSYS2 MINGW64 | Zig, libmpv/libtorrent pins, WiX | workflow |
| Windows arm64 | windows-11-arm + MSYS2 CLANGARM64 | Zig, aarch64 packages | build validado; empacotamento corrigido |
| macOS arm64 | macos-15 | Xcode, Homebrew, create-dmg | workflow |
| macOS x86_64 | macos-15-intel | Xcode/Homebrew Intel | experimental |
| Android | ubuntu-24.04 | SDK 36, NDK 27.1, Java 17 | APK/AAB validados |
| iOS | macos-15 | Xcode, XcodeGen | IPA unsigned validado |
| tvOS | macos-15 | XcodeGen/Xcode | pacote unsigned validado |
| Tizen/webOS | ubuntu-24.04 | zip/ar | pacotes unsigned validados |
| Roku | ubuntu-24.04 | zip | pacote validado |
| Raspberry Pi | ubuntu-24.04-arm | Zig/nfpm arm64 | build arm64; hardware pendente |

## Regras

- Fixar versões nos workflows.
- Não usar credenciais locais em CI.
- Não declarar suporte de loja sem conta/certificado.
- Flatpak não faz parte desta matriz.

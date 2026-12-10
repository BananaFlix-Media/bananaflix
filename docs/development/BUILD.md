# Build detalhado

## Desktop

```sh
zig build -Doptimize=ReleaseFast
./zig-out/bin/bananaflix
```

Opções úteis:

- `-Dheadless=true` — servidor sem SDL/X11.
- `-Dsystem-webp=true` — usa libwebp do sistema.
- `-Docr=true` — habilita OCR quando ONNX Runtime está disponível.
- `-Dcpu=x86_64_v2` — baseline de ISA usada nos releases Linux/Windows.
- `-Dnative-prefix=/caminho` — prefixo com `include/` e `lib/`.

## macOS

```sh
./scripts/install-macos-deps.sh create-dmg
./scripts/install-macos-ffmpeg.sh
./scripts/install-macos-mpv.sh
./scripts/build-app.sh
```

O bundle sai em `dist/BananaFlix.app`; o DMG é gerado quando `create-dmg` existe.

## Windows

Use MSYS2 MINGW64; os workflows instalam dependências fixadas e compilam
libmpv/libtorrent. O wrapper C++ é compilado por `sh` + `g++` (ou `$CXX`).

## Android

```sh
scripts/android-deps.py
scripts/zig-fetch-retry.sh --build-file build-android.zig
python3 scripts/android-build.py --apk dist/app.apk --aab dist/app.aab
```

Requer Android SDK/NDK fixados no workflow.

## iOS

```sh
scripts/ios-deps.py
scripts/zig-fetch-retry.sh --build-file build-ios.zig
python3 scripts/ios-device.py --ipa dist/app.ipa
```

## TV

```sh
./clients/tizen/build.sh
./clients/webos/build.sh
./clients/roku/build.sh
./clients/tvos/build.sh   # macOS + XcodeGen
```

## Limitações

Builds locais podem falhar por headers/bibliotecas ausentes; o CI é a referência
de ambiente completo. Registre a diferença em vez de declarar sucesso.

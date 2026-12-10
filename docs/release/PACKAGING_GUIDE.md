# Guia de empacotamento

## Linux

- AppImage: `packaging/AppRun`, runtime e árvore `usr/lib/bananaflix/`.
- DEB/RPM/Pacman: `packaging/nfpm.yaml`, com `${VERSION}` exportado.
- tar: inclui binários, wrapper, engines, web, scripts, data, docs e desktop file.
- ARM64: `linux-arm64.yml`, nfpm com `arch: arm64`.

## Windows

- ZIP portátil: executável + wrapper + DLL closure não-sistema.
- MSI: WiX, Manufacturer BananaFlix, assinatura Authenticode opcional.
- ARM64: ZIP nativo CLANGARM64; DLLs de sistema são proibidas no pacote.

## macOS

- App bundle e DMG; arquitetura verificada com `lipo`.
- Assinatura/notarização exigem certificado Apple.

## Android

- APK universal arm64 + AAB.
- Cópias TV/Fire TV do APK leanback, checksum próprio.
- Keystore de release é externo.

## iOS/tvOS

- IPA/app zip unsigned; assinatura/provisioning externos.

## Tizen/webOS/Roku

- `.wgt`, `.ipk`, zip de canal; assinatura de loja externa.

## Regras

- Nunca empacotar DLLs de sistema Windows.
- Nunca publicar arquivo vazio ou sem checksum.
- Nomear com produto, versão, plataforma, arquitetura e formato.

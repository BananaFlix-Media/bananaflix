# Android

## Alvo atual

- arm64-v8a.
- APK universal e AAB.
- Android TV/Google TV/Fire TV compartilham o APK com leanback.

## Build

`build-android.zig` compila a composição nativa com NDK fixado; o workflow
`android-apk.yml` instala SDK/NDK, compila dependências e chama
`scripts/android-build.py --apk ... --aab ...`.

## Assinatura

Sem `BANANAFLIX_ANDROID_KEYSTORE` e senhas, o APK é debug-signed. AAB para loja
exige keystore de release, Play Console e política de assinatura. Não publique
um APK debug como release de produção.

## Arquiteturas não suportadas

armv7 e x86_64 não são produzidos pela composição nativa atual. Não anuncie
esses ABIs até que dependências e build sejam implementados e testados.

## Validação

- Instalar em dispositivo/emulador arm64.
- Testar permissões, armazenamento, reprodução, rede e atualização.
- Em TV, validar D-pad, foco, banner e retorno.

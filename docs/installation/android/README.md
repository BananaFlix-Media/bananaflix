# Instalação — Android

## Requisitos

- Android moderno compatível com o SDK alvo do projeto.
- APK arm64-v8a; a composição nativa atual não produz armv7/x86_64.
- Espaço para mídia, cache e banco local.

## APK

1. Baixe `BananaFlix-<versão>-android.apk` (ou o APK de TV quando aplicável).
2. Permita instalação de fontes desconhecidas **apenas** para o gerenciador de
   arquivos/navegador usado.
3. Instale e abra. O APK de CI é assinado com chave de debug quando não há
   keystore configurado.
4. Para atualizações, use o mesmo pacote/assinatura.

## AAB

O AAB é destinado a distribuição por loja compatível. Ele não é instalado
diretamente no dispositivo; use o APK para sideload.

## Android TV / Google TV / Fire TV

O APK inclui `LEANBACK_LAUNCHER` e banner. Consulte
[Android TV](../../platforms/android-tv.md) e [Fire TV](../../platforms/fire-tv.md).
A navegação por D-pad precisa ser validada no dispositivo.

## Limitações

- Sem keystore de release, o APK é debug-signed.
- AAB/APK não foram validados em hardware nesta execução.
- Lojas (Google Play/Amazon) exigem contas e assinatura próprias.

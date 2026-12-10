# Android TV e Google TV

O APK Android inclui:

- `android.software.leanback` como recurso opcional/requerido conforme o
  manifesto;
- `LEANBACK_LAUNCHER`;
- banner de TV.

O workflow gera `BananaFlix-<versão>-android-tv.apk` como cópia verificada do
APK leanback. É o mesmo binário, não uma compilação separada; isso é explicitado
na release para não sugerir um cliente distinto.

## Validação pendente

- Navegação completa por D-pad.
- Foco visível e ordem de foco.
- Busca com controle remoto.
- Instalação via ADB/store.
- Reprodução e retomada.
- Comportamento em TV Box/AOSP.

Sem dispositivo físico, o estado é **build/teste automatizado**, não validado.

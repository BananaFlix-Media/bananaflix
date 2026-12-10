# Relatório de prontidão local de release

Data: 2026-12-10 · Host: Linux x86_64.

## Ferramentas presentes

Zig 0.17, Git, Python 3.12, Node 18, FFmpeg, ImageMagick, ferramentas básicas de
pacote. Sysroot privado com SQLite para testes.

## Ausentes

Android SDK/NDK, Xcode, WiX, certificados Apple/Android/Tizen/webOS/Roku,
`libtorrent`/SDL headers no host, hardware de TV/iPhone/Android/Raspberry Pi.

## Resultado

- Código e testes Zig: executados e aprovados.
- Pacotes Linux/ARM64/TV/Android/iOS/Windows ARM64: executados em CI.
- Assinatura e validação física: **BLOQUEADAS** por credenciais/hardware.
- Site: publicado via GitHub Pages e validado por HTTP.
- Release pública: não publicada até todos os gates serem atendidos.

## Próxima ação

Configurar secrets/certificados no repositório da organização e aprovar o
environment `release`; depois executar a tag e validar os downloads.

# Linux

## Alvos

- x86_64: AppImage, DEB, RPM, tar e instalador `.run`.
- arm64: tar, DEB e RPM (workflow `linux-arm64.yml`).
- Compatibilidade: pacote com alvo glibc 2.31+.

## Dependências de runtime

libmpv, SDL2, libtorrent-rasterbar, SQLite, X11/Xext, PulseAudio e drivers
gráficos do host. O AppImage empacota o que é redistribuível; bibliotecas do
sistema e drivers continuam responsabilidade do host.

## Empacotamento

Os scripts em `packaging/` geram DEB/RPM via nfpm e o AppImage via
`linuxdeploy`/runtime fixado. O workflow de release valida ISA baseline, conteúdo
e execução do AppImage.

## Flatpak

**Fora do escopo desta versão.** Não há manifesto, pacote ou workflow Flatpak.

## Limitações

- Assinatura de pacotes não é aplicada.
- ARM64 não foi validado em Raspberry Pi físico.
- O pacote de compatibilidade cobre glibc antigo, não drivers antigos.

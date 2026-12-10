# Raspberry Pi

## Alvo

Raspberry Pi OS 64-bit (arm64) e derivados com stack gráfica compatível.
O workflow `linux-arm64.yml` produz tar/DEB/RPM arm64; não há binário específico
de placa.

## Requisitos

- Sistema 64-bit.
- libmpv, SDL2, libtorrent-rasterbar, SQLite, X11/Wayland e drivers gráficos.
- Aceleração de hardware depende do modelo e do driver (V4L2/EGL/GLES).
- Memória suficiente para o cache de mídia e biblioteca.

## Instalação

Use o tarball arm64 ou o DEB/RPM. Em Raspberry Pi OS, instale as dependências de
runtime e execute `bananaflix`. Para vídeo 4K, valide o driver e a thermals.

## Validação pendente

- Reprodução local, HLS e torrent.
- Aceleração de vídeo por modelo.
- Interface em 1080p, controle e leitura.
- Instalação limpa e atualização.

Sem hardware, o estado é build ARM64, não validação física.

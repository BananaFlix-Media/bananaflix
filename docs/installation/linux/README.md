# Instalação — Linux

## Requisitos

- glibc 2.38+ para o pacote padrão; o pacote de compatibilidade tem como alvo
  glibc 2.31+.
- libmpv, SDL2, libtorrent-rasterbar, SQLite, X11/Xext e PulseAudio no runtime.
- x86_64 ou arm64.

## AppImage

```sh
chmod +x BananaFlix-<versão>-x86_64.AppImage
./BananaFlix-<versão>-x86_64.AppImage
```

## DEB

```sh
sudo apt install ./bananaflix_<versão>_amd64.deb
bananaflix
```

## RPM

```sh
sudo rpm -i bananaflix-<versão>-1.x86_64.rpm
bananaflix
```

## Tarball

```sh
tar -xzf bananaflix-<versão>-linux-x86_64.tar.gz
cd bananaflix-<versão>-linux-x86_64
./bananaflix
```

## ARM64 / Raspberry Pi

Use o tarball/DEB/RPM `arm64`/`aarch64` em um sistema 64-bit. Consulte
[Raspberry Pi](../../platforms/raspberry-pi.md).

## Dados

Configuração e banco: `~/.config/bananaflix/`. O caminho pode ser alterado por
variável de ambiente suportada; consulte a documentação de configuração.

## Limitações

- Flatpak está fora do escopo desta versão.
- Assinatura de pacotes não é aplicada por padrão.
- O AppImage não inclui todos os drivers proprietários; aceleração depende do host.

# LG webOS

## Cliente

`clients/webos/` contém o app webOS (`appinfo.json`, ícones e shell TV).
`clients/webos/build.sh` gera `BananaFlix-webos-unsigned.ipk`.

## Instalação de teste

1. Ative o modo desenvolvedor na TV LG.
2. Instale o webOS CLI (`ares`).
3. Empacote/assine com certificado de desenvolvedor LG.
4. Instale via `ares-install`.

## Loja

LG Content Store exige conta de parceiro, certificado, metadados e revisão.
O `.ipk` do CI é unsigned e não é um pacote de loja.

## Validação pendente

Controle remoto, foco, reprodução, rede e ciclo de vida do app.

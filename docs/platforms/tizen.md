# Samsung Tizen

## Cliente

`clients/tizen/` é um app web Tizen que carrega a interface TV do BananaFlix.
`clients/tizen/build.sh` gera `BananaFlix-tizen-unsigned.wgt` com `config.xml`,
`index.html` e ícone.

## Instalação de teste

1. Ative o modo desenvolvedor na TV.
2. Instale o Tizen Studio/CLI e conecte a TV.
3. Assine o `.wgt` com certificado de desenvolvedor Samsung.
4. Instale via `sdb`/Tizen Studio.

## Loja

A Samsung Seller Store exige conta, certificado de distribuição, metadados e
revisão. Nada disso é criado automaticamente pelo CI; o pacote é unsigned.

## Validação pendente

Navegação por controle, foco, reprodução, rede e retorno ao menu da TV.

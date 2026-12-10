# Roku

## Cliente

`clients/roku/` é um canal SceneGraph (BrightScript/XML). O build gera
`BananaFlix-roku-unsigned.zip` com manifesto, componentes e source.

## Instalação de teste

1. Ative o modo desenvolvedor no Roku.
2. Use o painel de desenvolvimento para fazer sideload do ZIP.
3. Valide navegação por D-pad, foco, reprodução e retorno.

## Publicação

O Roku Channel Store exige conta de desenvolvedor, assinatura do pacote,
metadados e revisão. O ZIP do CI é unsigned e não é um canal publicado.

## Limitações

O cliente é um shell SceneGraph; recursos avançados da UI desktop podem não ter
equivalente. A validação em hardware Roku é obrigatória antes de suporte.

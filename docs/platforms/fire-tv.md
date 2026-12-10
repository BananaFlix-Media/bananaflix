# Amazon Fire TV

Fire OS é baseado em Android; o APK leanback do BananaFlix é compatível com a
estrutura atual. O workflow gera uma cópia `firetv.apk` do mesmo APK Android TV.

## Requisitos e limitações

- Fire OS pode exigir versão mínima de Android e política própria de assinatura.
- A publicação na Amazon Appstore exige conta, assinatura e revisão da Amazon.
- O controle remoto da Fire TV tem botões específicos; a validação de foco e
  mídia precisa ser feita no dispositivo.
- Não há pacote Amazon-specific nesta versão; o APK compatível é o artefato real.

## Instalação de teste

Ative **Apps de fontes desconhecidas** no dispositivo, instale via `adb install`
ou Downloader, e valide rede, reprodução e retorno ao launcher.

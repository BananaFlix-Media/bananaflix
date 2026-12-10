# Guia do usuário

Este guia descreve a experiência real do BananaFlix. Recursos marcados como
**implementados** existem no código; a validação em cada dispositivo está na
[matriz de plataformas](../quality/PLATFORM_MATRIX.md).

## Navegação

- **Início:** continue assistindo, próximos episódios, recomendações e atalhos.
- **Busca:** uma consulta, várias fontes, resultados identificados por origem.
- **Catálogo:** filmes, séries, anime, TV, música, podcasts, audiolivros e leitura.
- **Biblioteca:** arquivos locais e servidores conectados.
- **Downloads:** fila, progresso, pausa, retomada e remoção.
- **Assistir:** player de vídeo, legendas, faixas de áudio e casting.
- **Leitura:** EPUB/PDF, mangá, quadrinho e webcomic.
- **Configurações:** aparência, fontes, rede, Web UI, privacidade e atualizações.

## Busca universal

Digite o título, cole um link ou peça em linguagem natural. A busca consulta as
fontes habilitadas e devolve uma lista normalizada. Use os filtros de categoria,
disponibilidade, qualidade e ordenação. Resultados de torrents só são abertos
quando a fonte e o usuário permitem.

## Reprodução

O player usa libmpv e aceita arquivos locais, HTTP/HLS, torrents e fluxos
suportados. Controles: play/pause, seek, volume, faixa de áudio, legenda,
qualidade, tela cheia, PiP e casting. O progresso é salvo no banco local.

## Leitura

Livros e quadrinhos têm leitores próprios. O leitor preserva progresso, permite
zoom, navegação por página/capítulo e não envia o conteúdo para a nuvem.

## Áudio

Música, rádio, podcasts e audiolivros compartilham fila, histórico e controles de
velocidade/sleep timer. Capas e metadados vêm dos arquivos ou de provedores
configurados.

## Fontes e plugins

Fontes e plugins são extensões explícitas. O host exige aprovação de conteúdo e
concessão de permissões; uma listagem no registro não é endosso. Consulte
[plugins](../plugins/README.md) e o [SDK](../sdk/README.md).

## Perfis e histórico

Perfis separam histórico, lista e preferências no mesmo dispositivo. O banco é
SQLite local. A sincronização entre dispositivos só existe quando uma integração
configurada a oferece; não é um serviço BananaFlix obrigatório.

## Atualizações

O atualizador consulta as releases oficiais no GitHub e verifica o SHA-256 antes
de instalar quando o pacote oferece essa etapa. Em plataformas sem assinatura
verificada, o sistema operacional pode exigir confirmação adicional.

## Limitações atuais

- Assinatura Apple, keystore Android, certificados Tizen/webOS e Roku não estão
  configurados neste repositório.
- Android é construído para arm64-v8a; armv7/x86_64 não são suportados pela
  composição nativa atual.
- TV clients são shells/pacotes sem validação em hardware nesta máquina.
- O lançamento público simultâneo depende dos blockers da
  [matriz de release](../release/RELEASE_MATRIX.md).

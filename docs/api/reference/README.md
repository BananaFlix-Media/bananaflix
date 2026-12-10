# Referência de endpoints

A fonte canônica é o contrato OpenAPI em [`api/openapi/v1.json`](../../../api/openapi/v1.json)
e o registro de operações em `src/services/ops_pure.zig`. Esta página resume as
famílias de rotas.

## Metadados

- `GET /api/v1/meta` — versão, links e capacidades.
- `GET /api/v1/health` — saúde do processo.

## Busca e catálogo

- `GET /api/search?q=...` — busca universal.
- `GET /api/catalog/...` — categorias e detalhes.
- `GET /api/library/...` — biblioteca, histórico e progresso.

## Reprodução

- `POST /api/play` — abre mídia.
- `POST /api/player/...` — play, pause, seek, volume, faixa e legenda.
- `GET /api/player/status` — estado atual.

## Downloads e torrents

- `GET /api/downloads` — fila e progresso.
- `POST /api/downloads/...` — adicionar, pausar, retomar e remover.
- Rotas de torrent só aceitam fontes/magnet autorizados pela política local.

## Configuração e integrações

- `GET/POST /api/settings/...` — preferências.
- `GET/POST /api/integrations/...` — Jellyfin, Plex, Audiobookshelf etc.

## Convenções

- Respostas JSON; erros com `error` e código HTTP.
- Parâmetros desconhecidos são rejeitados quando a rota é estrita.
- Operações mutáveis exigem token e, no MCP, tier apropriado.
- Campos marcados como experimentais podem mudar antes da 1.0.

Consulte o OpenAPI para parâmetros, tipos, respostas e códigos exatos.

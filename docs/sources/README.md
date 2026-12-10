# Fontes de conteúdo

Fontes são adaptadores que transformam um provedor em resultados normalizados.
Elas podem ser internas (`engines/`, `src/services/`) ou externas via SDK.

## Categorias

- Catálogo/metadados (TMDB, TVDB, Cinemeta etc.).
- Busca e resolução (plugins executáveis).
- Bibliotecas/servidores (Jellyfin, Plex, OPDS etc.).
- Índices de torrents (quando o usuário habilita).
- Leitura (Kavita, Komga, fontes de mangá/quadrinho).

## Regras

- O BananaFlix não inclui catálogo nem fontes habilitadas por padrão.
- O usuário é responsável por direitos e conformidade das fontes.
- Rate limits e deadlines são aplicados pelo host.
- Resultados devem ser normalizados e identificar a origem.
- Fontes mortas/instáveis devem ser removidas do starter pack.

## Registro

Consulte [`docs/SOURCE_REGISTRY.md`](../SOURCE_REGISTRY.md), os schemas em
`registry/schemas/` e a política de publicação. O índice oficial só deve ser
publicado com chave de produção e revisão.

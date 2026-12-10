# Erros, limites e paginação

## Formato

Erros usam JSON com uma mensagem legível e, quando disponível, um código estável:

```json
{"error":"missing bearer token","code":"unauthorized"}
```

## Códigos HTTP

- `400` parâmetro inválido.
- `401` token ausente/inválido.
- `403` operação bloqueada por política.
- `404` recurso/rota inexistente.
- `409` conflito de estado (ex.: player ocupado).
- `413` corpo acima do limite.
- `429` limite de requisições local.
- `500` falha interna; consulte os logs locais.

## Limites

- Corpos JSON têm limite por rota; uploads de mídia não passam pela API.
- Busca e resolução têm deadlines e cancelamento.
- O número de resultados é limitado pelo resolver.
- WebSocket e SSE têm heartbeat e fechamento por inatividade.

## Paginação

Rotas de catálogo/biblioteca usam `limit` e `offset`/cursor quando documentado no
OpenAPI. Não presuma que uma lista completa caiba em uma resposta.

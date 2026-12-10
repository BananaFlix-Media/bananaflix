# API local do BananaFlix

A API é servida pelo processo local em `127.0.0.1` (padrão `41595`) e exige um
bearer token. Ela existe para o web companion, automação local e agentes MCP; não
é uma API de nuvem.

## Camadas

- `/api` — superfície legada usada pela UI web e integrações existentes.
- `/api/v1` — fachada estável, versionada e descrita em OpenAPI.
- MCP — ferramentas de agente que chamam a API com política de tier.

## Início rápido

```sh
TOKEN=$(cat ~/.config/bananaflix/api.token)
curl -H "Authorization: Bearer $TOKEN" http://127.0.0.1:41595/api/v1/meta
```

## Documentos

- [Autenticação](AUTHENTICATION.md)
- [Referência](reference/README.md)
- [Erros e limites](ERRORS.md)
- [Versionamento](API_VERSIONING.md)
- [OpenAPI](openapi/README.md)
- [WebSocket](websocket/README.md)
- [Webhooks](webhooks/README.md)
- [MCP](../mcp.md)

O contrato publicado é `api/openapi/v1.json`; `docs/openapi.json` descreve a
superfície de operações do MCP e é verificado por teste de divergência.

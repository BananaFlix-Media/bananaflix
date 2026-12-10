# OpenAPI

- Contrato estável: [`api/openapi/v1.json`](../../../api/openapi/v1.json).
- Documento de operações MCP: [`docs/openapi.json`](../../openapi.json).
- Regeneração: `bananaflix-mcp --openapi > docs/openapi.json`.
- Verificação: o teste `openapi_pure` compara o documento commitado com o
  registro de operações e falha se houver divergência.

O contrato descreve autenticação bearer, parâmetros, respostas e extensões
`x-bananaflix-tier`/`x-bananaflix-fixed`. Use um validador OpenAPI 3.1 no CI ou
localmente antes de publicar mudanças.

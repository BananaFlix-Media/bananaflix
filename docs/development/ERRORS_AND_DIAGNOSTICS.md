# Erros e diagnósticos

O BananaFlix herda do núcleo OpalPlayer um sistema de logs com redaction e uma
ação **Copy diagnostics** na interface. Esta página documenta o contrato atual e
as lacunas que ainda precisam de implementação centralizada.

## O que existe

- `src/core/logs.zig` / `logs_pure.zig`: log em memória com limite e snapshot.
- `src/core/log_redact_pure.zig`: remove userinfo de URL, query/fragment,
  `Authorization`, tokens, magnet e outros segredos antes da cópia.
- `src/ui/drawer.zig`: ação “Copy diagnostics” com toast de sucesso/erro.
- Mensagens de player, rede, plugins e atualizações em seus módulos.
- Logs de MCP em `<config>/mcp-audit.jsonl` com ferramenta, tier e resultado.

## Contrato desejado para erros novos

```json
{
  "code": "PLAYER_SOURCE_TIMEOUT",
  "incident_id": "INC-...",
  "severity": "warning",
  "category": "network",
  "module": "playback",
  "operation": "open_media_source",
  "message": "A fonte demorou demais para responder.",
  "probable_cause": "A conexão expirou antes dos dados.",
  "suggested_action": "Verifique a conexão ou escolha outra fonte.",
  "retryable": true,
  "correlation_id": "corr-...",
  "technical": {"timeout_ms": 15000, "source_type": "hls"}
}
```

## Regras

- Não registrar senhas, cookies, tokens, chaves ou URLs assinadas.
- Preservar a operação e o módulo de origem.
- Diferenciar erro recuperável de erro que exige ação do usuário.
- Não transformar falha em sucesso aparente.
- Exportar um relatório copiável para análise por IA.

## Relatório para IA

```text
BANANAFLIX — RELATÓRIO DE DIAGNÓSTICO
ID:
CÓDIGO:
DATA:
VERSÃO:
PLATAFORMA:
MÓDULO:
OPERAÇÃO:
MENSAGEM:
CAUSA PROVÁVEL:
DEPENDÊNCIA:
DETALHES:
STACK:
AÇÕES SUGERIDAS:
DADOS SENSÍVEIS REMOVIDOS:
```

## Lacunas

A centralização de todos os erros em um único contrato, IDs de incidente e
correlação de fluxo completo ainda não foi implementada em todos os módulos. A
ação existente de copiar diagnósticos é a base; a expansão deve preservar a
redaction e ser coberta por testes de falha. Não trate esta página como prova de
que todos os erros já seguem o contrato.

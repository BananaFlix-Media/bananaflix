# WebSocket

O BananaFlix usa canais locais para eventos de player, progresso e estado de
downloads quando o cliente web está conectado. O canal não substitui a API REST:
comandos mutáveis continuam exigindo token e política.

## Regras

- Handshake autenticado; não aceite token em query string.
- Mensagens são JSON com `type` e `payload`.
- O servidor pode fechar conexões ociosas ou inválidas.
- Não envie conteúdo de mídia pelo WebSocket.
- Reconecte com backoff e revalide o estado via REST.

Os nomes de eventos e payloads são definidos no código do web companion; uma
especificação formal só deve ser publicada quando o contrato estiver congelado.

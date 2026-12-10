# Webhooks

Webhooks de saída não são um serviço obrigatório do BananaFlix nesta versão.
Integrações que precisam notificar sistemas externos devem usar a API local ou
um script/plugin explicitamente configurado pelo usuário.

## Se um webhook for adicionado

- Assine o corpo com HMAC e permita rotação de segredo.
- Use timeout, retry com backoff e limite de payload.
- Não envie tokens, cookies ou caminhos privados.
- Registre entregas e falhas localmente, sem telemetria remota.

Qualquer implementação futura deve ser documentada e testada antes de ser
anunciada como recurso.

# Autenticação e autorização

## Token local

O primeiro processo cria `<config>/api.token` com permissão de leitura apenas
para o proprietário. Envie-o como `Authorization: Bearer <token>`.

- O token não é enviado em URLs.
- O web companion usa cookie de sessão após o pareamento; o token não deve ser
  colocado em query string.
- Em modo LAN, use HTTPS/proxy confiável; o token continua sendo um segredo.

## Setup inicial

O primeiro administrador é criado com o código de setup exibido localmente. O
código é de uso único e não deve ser registrado em logs.

## MCP

`bananaflix-mcp` lê o mesmo token e aplica tiers (`read`, `write`, `playback`,
`destructive`). Operações destrutivas exigem confirmação explícita. A política e
o log de auditoria ficam em `<config>/mcp-audit.jsonl`.

## Boas práticas

- Rotacione o token se ele vazar.
- Não execute a API em `0.0.0.0` sem TLS e controle de rede.
- Não compartilhe o arquivo de token em anexos, issues ou capturas de tela.

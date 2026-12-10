# Solução de problemas

## O app não abre

- Verifique a arquitetura do pacote e a versão mínima do sistema.
- Linux: instale libmpv/SDL2/libtorrent e verifique o driver gráfico.
- macOS: Gatekeeper pode bloquear app não notarizado; use “Abrir” e verifique o
  hash. Não desative proteções globalmente.
- Windows: SmartScreen pode avisar sobre MSI não assinado; confira a origem.
- Android/iOS: o pacote precisa corresponder à arquitetura e à assinatura.

## Reprodução falha

- Teste um arquivo local antes de concluir que é a fonte.
- Verifique codecs/drivers e logs do player.
- Torrents dependem de peers, firewall e rede; uma fonte sem seeds não é bug do
  player.
- Legendas/áudio: confirme a faixa selecionada e o container.

## Rede/API

- A API escuta loopback por padrão. Para LAN, ative em Configurações → Web UI e
  proteja a rede.
- Token em `~/.config/bananaflix/api.token`.
- Firewall/proxy podem bloquear fontes e atualizações.

## Banco e atualização

Faça backup de `bananaflix.db` antes de atualizar. Se uma migração falhar, não
apague o banco original; preserve-o e abra uma issue.

## Como reportar

Inclua versão, plataforma, arquitetura, passos, logs relevantes e hash do pacote.
Remova tokens, caminhos pessoais e dados sensíveis. Consulte
[FAQ](FAQ.md) e [SECURITY.md](../../SECURITY.md).

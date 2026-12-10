# Privacidade

O BananaFlix é local-first:

- Não exige conta BananaFlix.
- Não inclui telemetria ou analytics por padrão.
- Histórico, preferências, progresso e credenciais ficam em SQLite local.
- Integrações externas (Jellyfin, Plex, TMDB, fontes, plugins) fazem suas próprias
  requisições e têm políticas próprias.
- O web companion/API local escuta loopback por padrão; LAN é opt-in.

## Dados locais

O diretório padrão é `~/.config/bananaflix/` em Linux/macOS, com banco,
configuração, token, logs e caches. Remova-o para apagar o estado local.

## Rede

O app pode consultar metadados, fontes e atualizações quando o usuário configura
ou habilita esses recursos. Não há um servidor central BananaFlix obrigatório.

## Direitos e contato

Consulte a [política completa](../security/PRIVACY_POLICY.md) e abra uma issue no
repositório oficial para dúvidas. Não publique dados pessoais em issues.

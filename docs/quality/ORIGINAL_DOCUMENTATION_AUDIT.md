# Auditoria de documentação original

Data: 2026-12-10 · Repositório: `BananaFlix-Media/bananaflix`

## Objetivo

Garantir que a documentação principal seja original do BananaFlix, descreva a
implementação real e não dependa de manuais do OpalPlayer ou de projetos de
referência.

## Inventário

- README institucional e `docs/index.md`.
- Getting started, guia do usuário e recursos.
- Instalação Windows/Linux/macOS/Android/iOS/TV.
- Plataformas: Windows, Linux, macOS, Android, Android TV, Fire TV, iOS, tvOS,
  Tizen, webOS, Roku, Raspberry Pi, Windows ARM64.
- Arquitetura e ADRs existentes.
- API, autenticação, erros, OpenAPI, WebSocket e webhooks.
- SDK, plugins, fontes, integrações e registro.
- Desenvolvimento, build, testes, GitHub Actions e release.
- Segurança, privacidade, licenciamento e distribuição.
- Releases, troubleshooting e FAQ.
- Relatórios de qualidade, migração e plataformas.

## Conteúdo original

Os guias novos foram escritos a partir do código, workflows e arquivos de
configuração do BananaFlix. Não foram copiados de READMEs externos. Referências
ao OpalPlayer aparecem apenas como crédito/procedência ou explicação do núcleo.

## Referências externas

Projetos como Rust Book, Kubernetes, Docker, GitHub, Python, FFmpeg, OpenAPI e
manuais de SDK foram usados apenas como inspiração de organização e clareza. Nenhum
texto, diagrama, exemplo ou identidade foi reproduzido.

## Correções

- README atualizado com logo/mascote oficiais, visão, recursos, arquitetura,
  plataformas, instalação, API/SDK, segurança, privacidade, licença, créditos,
  contribuição, roadmap e limitações.
- Removidas afirmações de que Tizen/webOS/tvOS/Roku não existiam.
- Corrigida a matriz Android (arm64 apenas) e o estado de assinatura.
- Removidas instruções de screenshot antigo no site.
- Links internos verificados; nenhum link local quebrado no inventário atual.
- Documentação de downloads aponta para Releases reais; o site consulta a API
  oficial em vez de manter uma lista manual.

## Preservação legal

`LICENSE`, `NOTICE`, `THIRD_PARTY_NOTICES.md`, `docs/NOTICE.md`,
`docs/licensing/`, créditos do OpalPlayer, extensão e dependências foram
preservados. O aviso upstream em `docs/NOTICE.md` foi reescrito como aviso de
proveniência, sem apagar obrigações.

## Limitações

- Documentação inicial em português brasileiro; documentação técnica herdada
  permanece em inglês e será traduzida gradualmente.
- Guias de lojas descrevem processos, mas não foram executados por falta de
  contas/certificados.
- Não há screenshots atuais de todas as plataformas; artwork oficial é usado
  quando não há captura verificada.

## Verificação

- Varredura de links relativos: 0 links quebrados.
- `python3 tests/test_features.py` verifica a presença dos guias referenciados.
- OpenAPI é verificado contra o registro de operações.

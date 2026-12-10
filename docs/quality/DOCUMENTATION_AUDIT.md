# Auditoria de documentação

Data: 2026-12-10 · Repositório: `BananaFlix-Media/bananaflix`

## Escopo

Foram revisados README, índice central, guias de usuário, instalação, plataformas,
arquitetura, API, SDK, plugins, fontes, integrações, desenvolvimento, segurança,
privacidade, licenciamento, distribuição, releases, solução de problemas e
relatórios de qualidade.

## Método

1. Inventário de arquivos em `docs/` e links relativos.
2. Comparação das afirmações com código/workflows reais.
3. Separação explícita entre implementado, testado e validado.
4. Verificação de links internos por script e pela suíte de features.
5. Revisão de referências ao repositório oficial, ao OpalPlayer e a componentes
   de terceiros.

## Resultado

- Índice central criado em `docs/index.md`.
- Guias de instalação para Windows, Linux, macOS, Android, iOS e TVs.
- Guias de plataforma para Windows, Linux, macOS, Android, Android TV, Fire TV,
  iOS, tvOS, Tizen, webOS, Roku e Raspberry Pi.
- API, autenticação, erros, OpenAPI, WebSocket, webhooks, SDK, plugins, fontes,
  integrações, desenvolvimento, segurança, privacidade, licenciamento,
  distribuição e releases documentados.
- Relatórios de release e workflows adicionados.
- README institucional atualizado com logo, mascote, visão, recursos, arquitetura,
  plataformas, instalação, API/SDK, segurança, licença, créditos e limitações.
- Referências ao repositório oficial atualizadas para
  `https://github.com/BananaFlix-Media/bananaflix`.
- Referências históricas ao repositório anterior preservadas apenas em
  `docs/quality/GIT_PROVENANCE_AUDIT.md`, ADR-0001 e no relatório de migração.
- Flatpak permanece explicitamente fora do escopo.

## Limitações conhecidas

- A documentação de usuário ainda não foi traduzida para todos os idiomas; o
  conteúdo inicial está em português brasileiro e inglês técnico.
- Guias de lojas (Apple, Google, Samsung, LG, Roku, Amazon) descrevem o processo,
  mas não foram executados por falta de contas/certificados.
- Validação física de TVs, Android, iOS e Raspberry Pi não foi realizada nesta
  máquina.
- A API WebSocket ainda não possui contrato congelado; a documentação descreve o
  comportamento e evita inventar nomes de eventos.

## Verificação

A suíte de features verifica a existência de arquivos de documentação
referenciados pelo README e por páginas institucionais. Divergências de contrato
OpenAPI são verificadas por teste dedicado. Consulte
`docs/quality/TEST_REPORT.md` para os resultados mais recentes.

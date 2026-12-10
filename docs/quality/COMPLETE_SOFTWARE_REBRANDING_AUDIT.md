# Auditoria completa de rebranding do software

Data: 2026-12-10 · Produto: BananaFlix · Repositório oficial:
`https://github.com/BananaFlix-Media/bananaflix`

## Escopo

Foram examinados aplicativo desktop, UI, temas, i18n, assets, Android, iOS,
clientes de TV, web companion, extensão, SDK, registro, scripts, instaladores,
workflows, site, documentação e testes.

## Identidade substituída

- Nome do produto, executáveis, títulos de janela, menu macOS, tela Sobre,
  splash/branding, pacotes e metadados.
- Android: `app.bananaflix`, `BananaFlixActivity`, `BananaFlixTorrentService`,
  JNI `Java_app_bananaflix_*`.
- iOS/tvOS: bundle IDs `app.bananaflix.*`; Tizen `org.bananaflix.tv`; webOS
  `org.bananaflix.app`.
- Variáveis `BANANAFLIX_*`, aliases de módulos `bananaflix-*`, símbolos C/JNI
  `bananaflix_*`.
- API v1, MCP, ação `play_on_bananaflix`, user agent e updater.
- Extensão BananaFlix Connect e seus manifestos/ícones.
- Site, README, documentação e pacotes.

## Identidade preservada por obrigação

- `OpalPlayer` e créditos a Palash Deb/contribuidores.
- Copyright, GPL-3.0, NOTICE, THIRD_PARTY_NOTICES, licenças de terceiros.
- URLs upstream legítimas (`OpalPlayer/OpalPlayer`, `OpalPlayer/plugins`,
  `debpalash/opal-plugins`) em comentários/testes de procedência.
- Identificadores reverse-DNS `com.salemnopturn.bananaflix*` mantidos para não
  quebrar atualizações/instalações existentes; não são a marca do produto.
- Notas históricas v0.9 e changelog pré-0.10.0.

## Assets

- `assets/brand/ícone.png` e `assets/brand/mascote.png` preservados byte-for-byte.
- Ícones de plataforma e site regenerados a partir do ícone oficial.
- Logos antigos removidos; capturas antigas arquivadas em
  `docs/upstream/legacy-visuals/` apenas como proveniência.
- Screenshots de marketing antigas removidas do site; artwork oficial usado no
  lugar.

## Migrações e compatibilidade

- Configuração/banco migram de nomes herdados para `bananaflix`.
- Variáveis antigas de ambiente não são mais a identidade principal; aliases
  históricos são tratados apenas onde necessário para migração.
- IDs de bundle estáveis foram mantidos para preservar atualização.
- Nenhuma migração de dados foi destrutiva.

## Verificação

- Segunda varredura de `Opal`/`opal`: resíduos apenas históricos, legais ou URLs
  upstream, documentados em `BRANDING_AND_DOCUMENTATION_AUDIT.md`.
- `zig build test` passou; suíte de features local falhou apenas por headers
  nativos ausentes no host.
- CI/Android/iOS/TV/Windows ARM64 foram executados no repositório novo; resultados
  finais em `docs/release/WORKFLOW_REPORT.md`.

## Pendências

- Validação visual em dispositivos físicos.
- Assinatura/notarização e lojas.
- Screenshots atuais do produto ainda não foram recapturados; o site usa artwork
  oficial e não anuncia capturas antigas como atuais.

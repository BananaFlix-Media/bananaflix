# Configurações do repositório oficial

Data: 2026-12-10 · Repositório: `BananaFlix-Media/bananaflix` · Conta de
autenticação: `XjonathandebritoX` (admin da organização).

## Estado verificado

| Configuração | Estado | Observação |
| --- | --- | --- |
| Organização proprietária | `BananaFlix-Media` | confirmado |
| Repositório | `BananaFlix-Media/bananaflix` | público |
| Branch padrão | `main` | confirmado |
| Remoto `origin` | `https://github.com/BananaFlix-Media/bananaflix.git` | push habilitado |
| Remoto histórico | removido | repositório antigo excluído; URL mantida apenas na documentação |
| Remoto upstream | `upstream` | `OpalPlayer/OpalPlayer` |
| Actions | habilitado | `allowed_actions: all`; token padrão `read` |
| Secrets | 0 | nenhum segredo migrado |
| Environments | 1 | `release` criado com revisor obrigatório `XjonathandebritoX` |
| Branch protection | ausente | nenhum ruleset configurado |
| GitHub Pages | configurado | build via workflow; https://bananaflix-media.github.io/bananaflix/ |
| Packages/GHCR | não verificado | depende do workflow Docker |
| Webhooks/deploy keys | nenhum | não migrados |

## Ações do proprietário

1. **Environment `release`:** já criado com revisor `XjonathandebritoX`;
   confirme a política de branches e adicione outros revisores se necessário.
2. **Secrets:** cadastrar os segredos usados pelos workflows:
   `TMDB_API_TOKEN`, `OMDB_API_KEY`, `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`,
   `AZURE_SUBSCRIPTION_ID`, `AZURE_SIGNING_ENDPOINT`,
   `AZURE_SIGNING_ACCOUNT`, `AZURE_SIGNING_PROFILE`,
   `BANANAFLIX_ANDROID_KEYSTORE`, `BANANAFLIX_ANDROID_KEYSTORE_PASSWORD`,
   `BANANAFLIX_ANDROID_KEY_ALIAS`, `BANANAFLIX_ANDROID_KEY_PASSWORD`,
   `AUR_SSH_PRIVATE_KEY`, `HOMEBREW_TAP_TOKEN`, `REGISTRY_SIGNING_KEY`.
   Nunca publique os valores.
3. **Apple:** Developer ID, notarização e provisioning iOS/tvOS.
4. **Android:** keystore de release e senhas; o build sem segredos é debug-signed.
5. **Tizen/webOS/Roku:** certificados e contas de loja.
6. **Pages:** já configurado para GitHub Actions; o endereço canônico é
   `https://bananaflix-media.github.io/bananaflix/`. O workflow `Site` publica
   a cada mudança em `website/`.
7. **Branch protection:** após a primeira execução verde, proteger `main` com
   PR obrigatório, checks do CI e proibição de force push.
8. **Pacotes:** verificar permissão de escrita do `GITHUB_TOKEN` para GHCR e
   visibilidade dos pacotes.
9. **Homebrew/AUR:** criar `BananaFlix-Media/homebrew-tap` e obter a chave AUR;
   os scripts já apontam para o novo namespace.
10. **Registro:** cerimônia da chave Ed25519 de produção e publicação do índice
    assinado.

## Não feito por segurança

- Não foram criados segredos fictícios.
- Não foi desabilitada proteção para permitir push.
- Não foi publicada release parcial.
- Não foi usado force push, reset ou clean.

## Site directory

The operational Astro site lives in `website/` (no duplicate site tree). Its
workflow is `.github/workflows/site.yml`, and it deploys to GitHub Pages at
`https://bananaflix-media.github.io/bananaflix/`. The older Cloudflare Pages
configuration is not the active production path in this repository. Renaming
the directory would break the verified deployment, so it is documented here as
an intentional structural decision.

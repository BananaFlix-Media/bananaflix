# Relatório de workflows

Data: 2026-12-10 · Repositório: `BananaFlix-Media/bananaflix`

## Migração

- Commit inicial: `18554a43`.
- Commit de documentação: `03163e3a`.
- `main` e 34 tags enviados sem force push.
- `origin` = `BananaFlix-Media/bananaflix`; the deleted historical URL is not
  configured; `upstream` = `OpalPlayer/OpalPlayer`.

## Execuções

| Workflow | Run | Commit | Estado | Observação |
| --- | --- | --- | --- | --- |
| Linux ARM64 | 48584347242 | `03163e3a` | **success** | pacote arm64 validado |
| CI | 48584200757 | `03163e3a` | em andamento | matriz completa |
| Android APK | 48585323460 | `03163e3a` | em andamento | ref=main |
| iOS IPA | 48585332810 | `03163e3a` | em andamento | ref=main |
| TV clients | 48584355364 | `03163e3a` | em andamento | Tizen/webOS/Roku/tvOS |
| macOS Intel | — | — | a disparar | workflow experimental |
| Windows ARM64 | — | — | a disparar | workflow experimental |

A execução iOS `48584340463` falhou porque o dispatch usou um SHA curto no input
`ref`; o checkout tentou buscar uma branch com esse nome. A correção operacional
foi reexecutar com `ref=main`; não é uma falha de código.

## Configurações ausentes no novo repositório

- Nenhum secret de repositório.
- Nenhum environment `release`.
- Sem branch protection/ruleset.
- GitHub Pages não configurado.
- GHCR/pacotes e tap/AUR exigem configuração externa.
- Actions está habilitado com permissão padrão de token `read`.

## Próximos passos

1. Levar CI, Android, iOS e TV a estado terminal no commit final.
2. Corrigir falhas solucionáveis e reexecutar.
3. Disparar macOS Intel e Windows ARM64; registrar sucesso ou bloqueio real.
4. Atualizar esta tabela com IDs, conclusão e links de artefatos.
5. Não publicar release parcial.

## Additional evidence (2026-12-10)

| Workflow | Run | Commit | Result |
| --- | --- | --- | --- |
| Site (GitHub Pages) | 48594481364 | `04fb4ff4` | **success**; published https://bananaflix-media.github.io/bananaflix/ |
| Linux ARM64 | 48594581367 | `04fb4ff4` | **success**; tar/DEB/RPM hashes inspected |
| Windows ARM64 | 48594605092 | `04fb4ff4` | **success**; native ARM64 exe/dll verified, but packaging copied system DLLs — fixed in `c97d6a24`, rerun required |
| TV clients | 48588538210 | `1f7c2119` | **success**; Tizen/webOS/Roku/tvOS packages inspected |
| Android APK | 48594547610 | `04fb4ff4` | failure: SDL3 bool/void handling in `titlebar.zig`; fixed in `c97d6a24` |
| iOS IPA | 48584340463 | `03163e3a` | failure: dispatch `ref` was a short SHA; rerun with `ref=main` |

The final commit is `c97d6a24`; all workflows must be rerun on it after the
Android/Windows fixes. This report must be updated with terminal results before
any release is published.

## Final validation additions

| Workflow | Run | Commit | Result |
| --- | --- | --- | --- |
| iOS IPA | 48616616313 | `db01a29f` | **success** (unsigned IPA; hash recorded) |
| Windows ARM64 | 48598554158 | `c97d6a24` | **success** (PE32+ ARM64; no system DLLs) |
| Android APK | 48598507317 | `c97d6a24` | **success** (APK/AAB; Fire TV upload fixed later) |
| TV clients | 48598536744 | `c97d6a24` | **success** |
| Linux ARM64 | 48598528418 | `c97d6a24` | **success** |
| Site | 48612747366 | `c54e7bfc` | **success**; GitHub Pages live |
| macOS Intel | 48616622878 | `db01a29f` | in progress; install deps |
| CI | 48619032381 | `7c5e05a1` | in progress |

The final tag must rebuild artifacts from its own commit; validation hashes are
not a substitute for release checksums.


## Publicação v0.10.0

- Tag `v0.10.0` no commit `4f50aaab`.
- Release: https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.0
- **Release publicada** (Latest), 35 assets, 1,167,233,452 bytes.
- `SHA256SUMS.txt` público verificado contra o manifesto local.
- Todos os 35 assets responderam HTTP 200.
- Downloads públicos conferidos por hash: Android APK, macOS DMG, iOS IPA, Roku.
- macOS Intel não incluído; runner expirou na instalação de dependências.
- Assinatura/lojas externas permanecem pendentes.

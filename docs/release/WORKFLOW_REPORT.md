# Relatório de workflows

Data: 2026-12-10 · Repositório: `BananaFlix-Media/bananaflix`

## Migração

- Commit inicial: `18554a43`.
- Commit de documentação: `03163e3a`.
- `main` e 34 tags enviados sem force push.
- `origin` = `BananaFlix-Media/bananaflix`; `previous-origin` =
  `salemnopturn/bananaflix`; `upstream` = `OpalPlayer/OpalPlayer`.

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

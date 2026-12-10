# Processo de release

## Pré-condições

1. `main` verde no CI.
2. Matriz de plataformas completa e artefatos validados.
3. Segredos de assinatura/lojas configurados quando exigidos.
4. Environment `release` com revisor aprovado.
5. Changelog e notas de versão prontos.
6. Nenhum artefato vazio ou simulacro.

## Fluxo

1. Atualize a versão em `build.zig.zon` e `CHANGELOG.md`.
2. Rode os testes locais/CI.
3. Crie a tag anotada `vX.Y.Z`.
4. Push da tag para `BananaFlix-Media/bananaflix`.
5. O workflow `release.yml` valida versão/visual, compila a matriz, gera
   `SHA256SUMS.txt` e aguarda aprovação do environment.
6. Aprove a publicação.
7. Verifique downloads, hashes, notas e links.
8. Anexe IPA/APK/TV se os jobs pós-publicação rodarem.
9. Registre o resultado em `docs/release/RELEASE_MATRIX.md` e
   `docs/release/WORKFLOW_REPORT.md`.

## Rollback

Não sobrescreva uma release publicada sem necessidade. Use uma nova versão
corretiva ou o procedimento em [ROLLBACK](../distribution/ROLLBACK.md). Nunca
use force push em tags.

# Versionamento

O BananaFlix usa SemVer `MAJOR.MINOR.PATCH`:

- **MAJOR:** mudança incompatível de API/contrato ou formato de dados sem
  migração automática.
- **MINOR:** recurso compatível.
- **PATCH:** correção compatível.

## Tags

Tags de release usam `vX.Y.Z` e devem coincidir com a versão do app. Tags antigas
são preservadas; não force push nem mova tags publicadas.

## Canais

- **Stable:** release completa, assinada quando aplicável.
- **Beta:** artefatos de validação, limitações explícitas.
- **Nightly:** builds de CI, sem promessa de suporte.

O canal e a versão devem aparecer no nome do artefato e nas notas.

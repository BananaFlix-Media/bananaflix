# Releases

## Índice

As notas históricas ficam em subdiretórios `v0.9.*` e são preservadas como
proveniência upstream. A release oficial do BananaFlix será publicada em
[GitHub Releases](https://github.com/BananaFlix-Media/bananaflix/releases).

## Estado

- **v0.10.1** foi publicada como release de manutenção do site, documentação e
  automação de segurança, com os artefatos do jogador reconstruídos na mesma
  versão:
  <https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.1>
- O build CI `48901315453` produziu todos os pacotes; o passo automático de
  publicação falhou apenas no achatamento dos SBOMs. A release foi montada a
  partir desses artefatos e o workflow foi corrigido em `ee7d3835`.
- A release final contém 37 assets, incluindo iOS, Android, TVs, desktop,
  ARM64, extensão e dois SBOMs; todos os downloads e digests foram verificados.
- **v0.10.0** permanece publicada em
  <https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.0> com 35
  assets históricos.
- Assinatura/notarização e lojas continuam externas.
- A matriz de artefatos e bloqueios está em
  [`docs/release/RELEASE_MATRIX.md`](../release/RELEASE_MATRIX.md).

## Publicação

Consulte [processo de release](../development/RELEASE.md),
[distribuição](../distribution/README.md) e
[prontidão](../release/RELEASE_READINESS.md).

# Distribuição

## Canais

- **GitHub Releases:** canal oficial de artefatos.
- **Lojas:** Google Play, App Store, Samsung, LG, Roku e Amazon são processos
  separados; um pacote no GitHub não significa publicação na loja.
- **Homebrew/AUR:** pacotes comunitários/gerenciados; exigem tokens/chaves e
  repositórios próprios.
- **Docker/GHCR:** servidor headless, quando publicado.

## Matriz

Consulte [RELEASE_MATRIX](../release/RELEASE_MATRIX.md) e
[PLATFORM_MATRIX](../quality/PLATFORM_MATRIX.md). Cada artefato deve registrar
produto, versão, plataforma, arquitetura, formato, commit, SHA-256, workflow e
status de validação.

## Regras

- Não publique release parcial como se fosse completa.
- Não invente assinatura, certificado ou validação física.
- Verifique downloads após publicar.
- Mantenha `SHA256SUMS.txt` e proveniência.
- Flatpak está fora do escopo atual.

## Assinatura e rollback

[Assinatura](SIGNING.md) · [Versionamento](VERSIONING.md) · [Rollback](ROLLBACK.md)

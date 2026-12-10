# Distribuição do BananaFlix

Canal oficial de artefatos:
[GitHub Releases](https://github.com/BananaFlix-Media/bananaflix/releases).

## Canais

| Canal | Conteúdo | Estado |
| --- | --- | --- |
| GitHub Releases | pacotes desktop, mobile, TV, checksums e notas | preparado; publicação depende dos gates |
| GitHub Pages | site institucional e central de downloads | publicado em https://bananaflix-media.github.io/bananaflix/ |
| Homebrew | formula macOS | depende de `BananaFlix-Media/homebrew-tap` e token |
| AUR | `bananaflix` e `bananaflix-bin` | depende de chave AUR e revisão |
| GHCR | servidor headless | depende do workflow Docker e permissão de pacote |
| Lojas | Apple, Google, Amazon, Samsung, LG, Roku | processos externos, não publicados |

## Matriz de artefatos

A fonte de verdade é [`docs/release/RELEASE_MATRIX.md`](release/RELEASE_MATRIX.md).
Nomes seguem produto, versão, plataforma, arquitetura e formato; cada release
inclui `SHA256SUMS.txt`.

## Assinatura

Assinatura/notarização são opcionais no CI e obrigatórias para distribuição
oficial quando a plataforma exige. Sem certificados, o artefato é `unsigned` e
deve ser identificado como tal. Consulte
[`distribution/SIGNING.md`](distribution/SIGNING.md).

## Atualizações

O updater consulta as releases oficiais e valida o SHA-256 quando disponível.
Nunca mova tags publicadas; correções usam uma nova versão.

## Flatpak

**Fora do escopo atual.** Não há manifesto, pacote ou workflow Flatpak.

## Regras

- Não publique uma matriz parcial como lançamento completo.
- Não declare publicação em loja sem aprovação real.
- Não invente assinaturas, hashes ou validação física.
- Preserve créditos, licenças e proveniência.

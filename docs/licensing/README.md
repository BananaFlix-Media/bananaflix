# Licenciamento e atribuição

## Licença do BananaFlix

GPL-3.0-only, preservando a licença do núcleo OpalPlayer e as obrigações das
dependências. O texto integral está em [`LICENSE`](../../LICENSE).

## Componentes principais

- OpalPlayer — núcleo nativo, GPL-3.0; créditos a Palash Deb e contribuidores.
- mpv/libmpv, libtorrent-rasterbar, SDL2, dvui, SQLite, sqlite-vec, ONNX Runtime,
  whisper.cpp, Ghostty, libwebp, yt-dlp, streamlink e outros mantêm suas licenças.
- A extensão BananaFlix Connect é derivada da extensão OpalPlayer, GPL-3.0;
  provenance em [`extension/UPSTREAM.md`](../../extension/UPSTREAM.md).

## Documentos

- [`NOTICE`](../../NOTICE)
- [`THIRD_PARTY_NOTICES.md`](../../THIRD_PARTY_NOTICES.md)
- [Licenciamento e atribuição](LICENSING_AND_ATTRIBUTION.md)
- [Auditoria de terceiros](THIRD_PARTY_AUDIT.md)
- [`docs/NOTICE.md`](../NOTICE.md) — aviso upstream preservado

## Regras

Não remova copyright, avisos ou créditos. Não relicense código de terceiros.
Novas dependências exigem auditoria de compatibilidade com GPL-3.0 antes de
entrar no produto.

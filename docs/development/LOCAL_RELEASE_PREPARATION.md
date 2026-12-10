# Preparação local de release

1. Atualize a versão em `build.zig.zon` e `CHANGELOG.md`.
2. Verifique a árvore Git e não inclua artefatos/segredos.
3. Execute `zig build test` e `zig build test-agentic`.
4. Execute o build de release da plataforma com as dependências documentadas.
5. Gere o pacote e o SHA-256 em `dist/release-staging/`.
6. Verifique o conteúdo (não apenas o nome do arquivo).
7. Assine quando houver certificado; caso contrário, registre `unsigned`.
8. Nunca publique um artefato de staging como release sem checksum e validação.
9. Use o workflow oficial para a publicação; não faça upload manual de artefatos
   não rastreáveis.

## Comandos de referência

```sh
zig build -Doptimize=ReleaseFast
zig build test
python3 scripts/check-release-version.py v0.10.0
python3 scripts/release-media.py v0.10.0
```

## Limitações

Este host não possui toolchains Apple/Android/TV nem certificados. A release
oficial é construída e validada nos runners; o staging local é apenas uma
preparação reproduzível.

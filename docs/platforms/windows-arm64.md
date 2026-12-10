# Windows ARM64 (experimental)

O workflow `windows-arm64.yml` usa um runner Windows ARM64 e MSYS2 CLANGARM64
para compilar nativamente. Ele instala libmpv, libtorrent, SDL2, SQLite, FFmpeg e
WebP para aarch64 e desabilita OCR porque o ONNX Runtime fixado do job x86_64
não é usado nesse alvo.

## Estado

Experimental. O workflow precisa de uma execução verde e de validação em
dispositivo antes de entrar na matriz de release. Se falhar, o motivo deve ser
registrado em `docs/release/WORKFLOW_REPORT.md`; não publique um ZIP x86_64
rotulado como ARM64.

## Validação

- Verificar `file`/PE machine do `.exe` e do wrapper.
- Confirmar DLL closure e ausência de dependências x86_64.
- Testar reprodução, rede, atualização e instalação.

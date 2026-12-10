# Testes

## Suítes

- `zig build test` — unidade e testes agregados do núcleo.
- `zig build test-agentic` — caminhos de agente/MCP.
- `zig build test-native-http` / `test-native-downloads` — seams nativos.
- `zig build test-native-ui` — UI nativa em display virtual (Linux/macOS).
- `python3 tests/test_features.py` — inventário estático/funcional.
- `node --test` em `extension/` — extensão.
- Testes de plataforma: Android/iOS/TV workflows.

## Execução local

```sh
zig build test --summary all
python3 tests/test_features.py --results /tmp/bananaflix-results.json
```

Alguns testes precisam de SQLite, libtorrent, SDL/X11 ou rede. Ausência de
dependência é registrada como falha de ambiente, não como sucesso.

## Regras

- Não remova testes para deixar o CI verde.
- Não use `continue-on-error` para esconder falhas críticas.
- Corrija a causa raiz e reexecute.
- Anexe logs/IDs de execução ao relatório de testes.

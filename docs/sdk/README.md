# SDK Python do BananaFlix

O SDK fica em [`sdk/python/`](../../sdk/python/) e expõe o CLI `bfx` para criar,
validar, empacotar e assinar fontes/plugins. Ele é destinado a autores de fontes,
não é necessário para usar o aplicativo.

## Instalação

```sh
python3 -m pip install -e sdk/python
bfx --help
```

## Fluxo

```sh
bfx init ./minha-fonte --id app.exemplo.minha-fonte --name "Minha fonte" --category movies
bfx validate ./minha-fonte
bfx test ./minha-fonte --query "exemplo"
bfx build ./minha-fonte
```

## Manifesto

O manifesto declara id, nome, versão, categoria, executáveis (`search`,
`resolve`, `trending`), permissões e compatibilidade. O host valida esquema,
caminhos e permissões antes de executar.

## Assinatura

O SDK calcula digests determinísticos e verifica envelopes Ed25519. A chave de
produção do registro não é distribuída no repositório; cerimônias de chave são
responsabilidade do proprietário.

## Compatibilidade

- Python 3.10+.
- Protocolo JSON documentado em [`docs/PLUGIN_SOURCE_SDK.md`](../PLUGIN_SOURCE_SDK.md).
- Mudanças incompatíveis exigem nova versão do protocolo e migração.

Consulte o exemplo funcional em
[`examples/plugins/bananaflix-hello/`](../../examples/plugins/bananaflix-hello/).

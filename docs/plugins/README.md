# Plugins e fontes

O BananaFlix suporta fontes/plugins executáveis e um caminho Lua quando o
interpretador está disponível. Todo plugin é código de terceiros e não é
confiável por padrão.

## Modelo de segurança

1. O usuário instala ou adiciona uma fonte explicitamente.
2. O host valida manifesto, caminhos e permissões.
3. O conteúdo é aprovado antes de ser executado.
4. O plugin recebe apenas as permissões concedidas.
5. Saída é validada e limitada; falhas não derrubam o host.

## Estrutura

```text
my-plugin/
  manifest.json
  search            # executável ou script
  resolve
  trending          # opcional
```

O protocolo troca JSON por stdin/stdout, com deadline e limite de tamanho.
Consulte [`docs/PLUGIN_SOURCE_SDK.md`](../PLUGIN_SOURCE_SDK.md) e o
[SDK](../sdk/README.md).

## Publicação

O registro usa schemas em [`registry/schemas/`](../../registry/schemas/) e
políticas em [`registry/policies/`](../../registry/policies/). Listagem não é
endosso; assinatura e revisão são etapas separadas.

## Depuração

Use `bfx test`, execute o plugin manualmente com uma entrada JSON e verifique os
logs do host. Nunca conceda permissões amplas para “fazer funcionar”.

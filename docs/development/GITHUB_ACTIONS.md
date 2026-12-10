# GitHub Actions

## Workflows

| Workflow | Função |
| --- | --- |
| `ci.yml` | unidade, features, nativos, extensão, OpenAPI, Docker, smoke |
| `release.yml` | matriz de release e publicação |
| `linux-compat.yml` | pacote glibc antigo |
| `linux-arm64.yml` | Linux ARM64 |
| `android-apk.yml` | APK/AAB e cópias TV/Fire |
| `ios-ipa.yml` | IPA não assinado |
| `tv-clients.yml` | Tizen, webOS, Roku e tvOS |
| `macos-intel.yml` | macOS Intel experimental |
| `windows-arm64.yml` | Windows ARM64 experimental |
| `docker.yml` | imagem GHCR |

## Regras

- Runners e versões de ferramentas são fixados.
- Segredos vêm de GitHub Secrets/Environments; nunca são commitados.
- O job `publish` usa o environment `release`; o proprietário deve configurar
  revisores e segredos.
- Artefatos devem ter checksum e nome com produto/versão/plataforma/arch.
- Falha de plataforma obrigatória bloqueia a release; não publique matriz parcial.

## Diagnóstico

```sh
gh run list -R BananaFlix-Media/bananaflix
gh run view <id> -R BananaFlix-Media/bananaflix --log-failed
```

Registre IDs, commit e resultado em `docs/release/WORKFLOW_REPORT.md`.

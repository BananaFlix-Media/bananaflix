# Matriz de plataformas

Atualizado em 2026-12-10 · Repositório oficial:
`https://github.com/BananaFlix-Media/bananaflix`

Legenda: **NI** não iniciado, **DEV** em desenvolvimento, **IMP** implementado,
**CMP** compilado, **PKG** pacote gerado, **TST** testado automaticamente,
**VAL** validado em hardware/ambiente limpo, **BLK** bloqueado, **NS** não
suportado.

| Alvo | Arch | Código | Build | Pacote | Assinatura | Teste | Validação | Estado / evidência |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Linux desktop | x86_64 | IMP | CMP | AppImage/DEB/RPM/tar/.run | não assinado | TST | CI | **CMP/TST** — `release.yml`; CI final pendente |
| Linux desktop | arm64 | IMP | CMP | tar/DEB/RPM | não assinado | TST | CI | **CMP/TST** — run `48584347242` |
| Linux compat | x86_64 | IMP | CMP | DEB fontes | não assinado | TST | CI | **CMP/TST** — `linux-compat.yml` |
| Windows | x86_64 | IMP | CMP | MSI/ZIP | Authenticode opcional | TST | CI | **CMP/TST** — `release.yml`; CI final pendente |
| Windows | arm64 | IMP experimental | CMP | ZIP | não assinado | TST | dispositivo | **CMP/TST** — run 48598554158; hardware pendente |
| macOS | arm64 | IMP | CMP | app ZIP/DMG/tar | Developer ID opcional | TST | CI | **CMP/TST** — release run 48605740408 |
| macOS | x86_64 | IMP experimental | em validação | app ZIP/DMG | Developer ID opcional | TST | dispositivo | **DEV** — `macos-intel.yml` |
| Android | arm64-v8a | IMP | CMP | APK/AAB | debug/keystore | TST | dispositivo | **CMP/TST** — run 48598507317; keystore pendente |
| Android TV/Google TV | arm64-v8a | IMP | CMP | APK leanback | debug/keystore | TST | dispositivo | **CMP** compatível; D-pad pendente |
| Fire TV | arm64-v8a | IMP | CMP | APK leanback | Amazon | TST | dispositivo | **CMP** compatível; Fire OS pendente |
| iOS/iPadOS | arm64 | IMP | CMP | IPA unsigned | Apple | TST | dispositivo | **CMP/TST** — run 48598518074; assinatura pendente |
| tvOS | arm64 | IMP | CMP | app zip unsigned | Apple | TST | dispositivo | **CMP/TST** — run 48598536744; assinatura pendente |
| Tizen | web | IMP | CMP | `.wgt` unsigned | Samsung | TST | dispositivo | **CMP/TST** — run 48598536744; certificado pendente |
| webOS | web | IMP | CMP | `.ipk` unsigned | LG | TST | dispositivo | **CMP/TST** — run 48598536744; certificado pendente |
| Roku | SceneGraph | IMP | CMP | canal zip unsigned | Roku | TST | dispositivo | **CMP/TST** — run 48598536744; assinatura pendente |
| Raspberry Pi | arm64 | IMP | CMP | tar/DEB/RPM | não assinado | TST | hardware | **CMP**; validação física pendente |

## Web companion

| Superfície | Estado | Evidência |
| --- | --- | --- |
| UI web servida pelo desktop | Implementada e rebrandada | `web/`, `src/services/remote_static.zig` |
| PWA install | Herdada | `web/manifest.webmanifest` |
| LAN remote | Opt-in, loopback padrão | `access_pure.zig` |
| Identidade BananaFlix | Implementada | título, manifesto, ícone |
| Extensão BananaFlix Connect | Vendored/rebranded | `extension/`, GPL-3.0 |

## Arquiteturas não suportadas

- Android armv7/x86_64: a composição nativa atual é arm64-v8a; não anuncie esses
  ABIs.
- Windows ARM64 e macOS Intel são experimentais até execução verde + validação.
- Flatpak está **fora do escopo** desta versão; não há manifesto, pacote ou
  workflow.

## Não declarado

Nenhuma release pública completa foi publicada. A matriz não declara suporte
simultâneo nem validação em hardware sem evidência. Consulte
`docs/release/RELEASE_MATRIX.md` e `docs/release/WORKFLOW_REPORT.md`.


## Release v0.10.0

Publicada como **pre-release** em
<https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.0> com 35
assets. macOS Intel não está incluído; Android/iOS/TVs permanecem unsigned. A
release não deve ser apresentada como estável ou como publicação em lojas.

# Matriz de release

Versão de referência: **0.10.0 (pré-release)** · Commit de migração:
`18554a43` · Commit de documentação: `03163e3a` · Atualizado em 2026-12-10.

Legenda: **IMP** implementado, **CMP** compilado, **PKG** pacote gerado,
**TST** teste automatizado, **VAL** validado no dispositivo, **BLK** bloqueado,
**NS** não suportado.

| Plataforma | Arch | Código | Build | Pacote | Assinatura | Teste | Validação | Workflow | Estado |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Linux | x86_64 | IMP | CMP | AppImage/DEB/RPM/tar/.run | não assinado | TST | CI | `release.yml`, `ci.yml` | CMP/TST |
| Linux | arm64 | IMP | CMP | tar/DEB/RPM | não assinado | TST | CI | `linux-arm64.yml` | CMP/TST (run 48584347242) |
| Linux compat | x86_64 | IMP | CMP | DEB sources | não assinado | TST | CI | `linux-compat.yml` | CMP/TST |
| Windows | x86_64 | IMP | CMP | MSI/ZIP | Authenticode opcional | TST | CI | `release.yml` | CMP/TST |
| Windows | arm64 | IMP experimental | CMP | ZIP | não assinado | TST | dispositivo | `windows-arm64.yml` | CMP; correção de DLL pendente de rerun |
| macOS | arm64 | IMP | CMP | app ZIP/DMG/tar | Developer ID opcional | TST | CI | `release.yml` | CMP/TST |
| macOS | x86_64 | IMP experimental | em validação | app ZIP/DMG | Developer ID opcional | TST | dispositivo | `macos-intel.yml` | experimental |
| Android | arm64-v8a | IMP | CMP | APK/AAB | debug/keystore | TST | dispositivo | `android-apk.yml` | CMP; assinatura pendente |
| Android TV/Google TV | arm64-v8a | IMP | CMP | APK leanback | debug/keystore | TST | dispositivo | `android-apk.yml` | compatível; validação pendente |
| Fire TV | arm64-v8a | IMP | CMP | APK leanback | Amazon | TST | dispositivo | `android-apk.yml` | compatível; validação pendente |
| iOS/iPadOS | arm64 | IMP | CMP | IPA unsigned | Apple | TST | dispositivo | `ios-ipa.yml` | BLK assinatura |
| tvOS | arm64 | IMP | CMP | app zip unsigned | Apple | TST | dispositivo | `tv-clients.yml` | CMP/TST; BLK assinatura |
| Tizen | web | IMP | CMP | `.wgt` unsigned | Samsung | TST | dispositivo | `tv-clients.yml` | CMP/TST; BLK certificado |
| webOS | web | IMP | CMP | `.ipk` unsigned | LG | TST | dispositivo | `tv-clients.yml` | CMP/TST; BLK certificado |
| Roku | SceneGraph | IMP | CMP | canal zip unsigned | Roku | TST | dispositivo | `tv-clients.yml` | CMP/TST; BLK assinatura |
| Raspberry Pi | arm64 | IMP | CMP | tar/DEB/RPM arm64 | não assinado | TST | hardware | `linux-arm64.yml` | CMP; hardware pendente |

## Artefatos e hashes

Os hashes são registrados após cada execução em `docs/quality/CI_EVIDENCE.md`.
Não invente um hash. Um artefato só entra na release depois de checksum,
conteúdo e smoke test verificados.

## Bloqueios externos

1. Apple Developer ID/notarização e provisioning iOS/tvOS.
2. Keystore Android de release e secrets do repositório.
3. Certificados/contas Samsung Tizen, LG webOS e Roku.
4. Conta Amazon Appstore e requisitos de Fire OS.
5. Dispositivos físicos para validar TVs, Android, iOS e Raspberry Pi.
6. Environment `release` com revisor e segredos no novo repositório.
7. Chave Ed25519 de produção do registro.

## Regra de publicação

A release pública simultânea só pode ser declarada quando todos os alvos
obrigatórios tiverem pacote real, checksum, workflow terminal e status de
validação documentado. Pacotes unsigned são permitidos como artefatos de
validação, não como suporte de loja.

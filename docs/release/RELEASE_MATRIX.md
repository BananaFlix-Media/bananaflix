# Matriz de release

Versão de referência: **0.10.1 (publicada)** · Tag: `v0.10.1` ·
Commit: `d77ffd9f` · Atualizado em 2026-12-12.

Legenda: **IMP** implementado, **CMP** compilado, **PKG** pacote gerado,
**TST** teste automatizado, **VAL** validado no dispositivo, **BLK** bloqueado,
**NS** não suportado.

> A tabela abaixo preserva a validação por plataforma feita antes da tag. Os
> pacotes públicos da v0.10.1 foram reconstruídos pela run `48901315453`; os
> hashes publicados são a autoridade desta release.

| Plataforma | Arch | Código | Build | Pacote | Assinatura | Teste | Validação | Workflow | Estado |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Linux | x86_64 | IMP | CMP | AppImage/DEB/RPM/tar/.run | não assinado | TST | CI | `release.yml`, `ci.yml` | CMP/TST |
| Linux | arm64 | IMP | CMP | tar/DEB/RPM | não assinado | TST | CI | `linux-arm64.yml` | CMP/TST (run 48584347242) |
| Linux compat | x86_64 | IMP | CMP | DEB sources | não assinado | TST | CI | `linux-compat.yml` | CMP/TST |
| Windows | x86_64 | IMP | CMP | MSI/ZIP | Authenticode opcional | TST | CI | `release.yml` | CMP/TST |
| Windows | arm64 | IMP experimental | CMP | ZIP | não assinado | TST | dispositivo | `windows-arm64.yml` | CMP/TST — run 48598554158; hardware pendente |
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

## Evidências de artefatos (validação, não Release publicada)

| Plataforma | Run | Artefato | SHA-256 |
| --- | --- | --- | --- |
| Linux ARM64 | 48598528418 | tar.gz | `1f023e8b140da8cd7a2965025f7406f6cd5c9d2b2423ae41404e2a9e4fb1dab5` |
| Linux ARM64 | 48598528418 | DEB | `18ce368f8c1ef15021be5067884ec8893481abf43eeac7ddae8a45b85a51f93e` |
| Linux ARM64 | 48598528418 | RPM | `0eea707e52e8d7e66858cf9445781e80eb34ef23d7bab7eabd4c8b2ab3ac04d9` |
| Windows ARM64 | 48598554158 | inner zip | `b62acf6e4e2d5c3fac32a77dd924c587bda7d15b591e016582e0ef428f95e8cd` |
| Tizen | 48598536744 | `.wgt` | `a426b87fdeec21de44ab8deadee7cc6f923f28685ede1eaf511a3a7af4689efd` |
| webOS | 48598536744 | `.ipk` | `aa1a7c58cb63695cdc3f206ae345b87d11504591e4befc2675277321e71b5fa2` |
| Roku | 48598536744 | zip | `1093b3efab45064bffcdadb02affb69ab257c80d6641c98baf34dbf7b89b547a` |
| tvOS | 48598536744 | zip | `f3cfbf974082a730623318ed4cc8236e468e791c65f9ad0e5d3307faae6f29a2` |
| iOS | 48598518074 | IPA | `61489fc4c985850008d77b74413d7e08ad7e74eff12d783fe1f264d36e784ba0` |
| Android | 48598507317 | APK | `910adf77a5a733c0cd114403950ed2b812c5c3cd81fccdb4380116927471509d` |
| Android | 48598507317 | AAB | `b5c54df36b8dca3676d0c51c86cdf67860dbd329cb5116dc5668a17a6e909481` |

Esses hashes são de runs de validação. A Release oficial deve ser reconstruída a
partir da tag final e ter seus próprios checksums; não reutilize hashes de um
commit diferente sem declarar a proveniência.


## Publicação v0.10.1

- Tag: `v0.10.1` (commit `d77ffd9f`), criada depois do CI verde
  `48891793697`.
- Release: https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.1
- Estado: **release publicada e Latest** (unsigned, com limitações externas).
- Build: release run `48901315453`; todos os jobs de plataforma passaram.
- Publicação: o passo automático de publish falhou ao gerar checksums porque os
  SBOMs estavam em subdiretórios. A release foi montada a partir dos artefatos CI
  da mesma tag e o workflow foi corrigido em `ee7d3835`.
- 37 assets finais; iOS pela run `48911558703`; Android (APK/AAB/TV/Fire) pela
  run `48911563105`, reexecutada com sucesso após HTTP 429 do Maven Central.
- `SHA256SUMS.txt` final: 36 arquivos, hash do manifesto
  `4a9c373dc4ef2c861f524fb47ec2e2e112d654a584303539f1fa103a83d3042b`.
- Todos os 37 assets responderam HTTP 200 e os digests da API coincidem com o
  manifesto; APK e AAB foram baixados novamente e conferidos.
- `bananaflix-website.cdx.json` e `bananaflix-extension.cdx.json` anexados e
  incluídos no manifesto.
- macOS Intel ausente e documentado; Android/iOS/TVs continuam unsigned e sem
  publicação em lojas.

## Publicação v0.10.0 (histórico)

- Tag: `v0.10.0` (commit `4f50aaab`).
- Release: https://github.com/BananaFlix-Media/bananaflix/releases/tag/v0.10.0
- Estado: release histórica, 35 assets, todos HTTP 200.
- `SHA256SUMS.txt`: hash
  `022139ed02e68cf439746b1b97fa57624795dbb56ab9cbb7de317d7c1e80fefb`.

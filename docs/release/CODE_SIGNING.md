# Assinatura de código

## Windows

Authenticode via Azure Trusted Signing ou certificado do proprietário. Segredos:
`AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`,
`AZURE_SIGNING_ENDPOINT`, `AZURE_SIGNING_ACCOUNT`, `AZURE_SIGNING_PROFILE`.
Sem eles, o MSI/ZIP é unsigned e o SmartScreen pode avisar.

## macOS

Developer ID Application + notarização. Requer conta Apple, certificado e
credenciais. Sem isso, o app é unsigned e o Gatekeeper pode bloquear.

## iOS/tvOS

Apple Development/Distribution, App ID, provisioning e dispositivo. O IPA do CI
é unsigned e não instala sozinho.

## Android

Keystore de release + alias/senhas em secrets. Sem isso, o APK é debug-signed.
Não use debug keystore para produção.

## Tizen/webOS/Roku

Certificados e contas de parceiro são externos. O CI produz pacotes unsigned.

## Regras

- Chaves nunca no repositório.
- Não fabrique assinaturas.
- Verifique o artefato final, não apenas o log do signer.
- Registre fingerprint/resultado sem expor segredo.

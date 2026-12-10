# iOS e iPadOS

## Estado

Projeto Swift/ObjC em `mobile/ios/`, workflow `ios-ipa.yml` produz IPA não
assinado. O app usa o mesmo núcleo compartilhado e a ponte nativa do projeto.

## Requisitos

- macOS + Xcode.
- Conta Apple, App ID, certificado e provisioning para dispositivo.
- Ferramenta de sideload ou Xcode para instalar o IPA assinado pelo usuário.

## Distribuição

- App Store: não publicada; requer conta de desenvolvedor e revisão.
- TestFlight: requer App Store Connect e assinatura.
- Sideload: possível com assinatura própria, sujeita às regras da Apple.

## Validação

Instalar em iPhone/iPad físico, testar orientação, reprodução, armazenamento,
rede e ciclo de vida. Sem dispositivo e assinatura, o IPA é somente artefato de
build.

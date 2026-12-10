# Instalação — iOS/iPadOS

## Requisitos

- macOS com Xcode para compilar.
- Conta Apple e provisionamento para instalar em dispositivo físico.
- IPA sem assinatura não instala sozinho; use AltStore/Sideloadly/Xcode com sua
  própria conta.

## Build e IPA

O workflow `ios-ipa.yml` produz um IPA **não assinado** quando executado. Para
instalar:

1. Baixe o IPA.
2. Assine com seu certificado/perfil usando a ferramenta escolhida.
3. Instale no dispositivo e confie no perfil de desenvolvimento.

## App Store

Não há publicação na App Store nesta versão. O processo exige conta de
desenvolvedor, App ID, certificados, provisioning e revisão da Apple.

## Limitações

- Sem assinatura Apple, o IPA é apenas um artefato de build.
- Validação em iPhone/iPad físico não foi executada.
- O cliente herda o preview do núcleo; consulte a matriz de plataformas.

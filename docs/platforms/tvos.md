# Apple tvOS

## Cliente

`clients/tvos/` contém um app SwiftUI que carrega a interface TV do BananaFlix.
`clients/tvos/build.sh` gera um app não assinado e o workflow `tv-clients.yml`
empacota `BananaFlix-tvos-unsigned.zip`.

## Build

Requer XcodeGen e Xcode. O workflow roda em macOS e verifica o `Info.plist`
dentro do bundle.

## Assinatura e loja

- Apple TV App Store exige conta, certificados, provisioning e revisão.
- Sem assinatura, o zip não instala em Apple TV real.
- Validação de foco com Siri Remote e reprodução não foi executada.

## Limitações

O cliente é um shell de TV; recursos que dependem de teclado/ponteiro devem ser
adaptados ou documentados como indisponíveis.

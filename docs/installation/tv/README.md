# Instalação — TVs

Os clientes de TV ficam em `clients/`. Eles são shells/pacotes que carregam a
interface TV do BananaFlix ou implementam uma tela SceneGraph/SwiftUI. Nenhum
pacote é assinado para loja nesta versão.

| Plataforma | Pacote | Estado |
| --- | --- | --- |
| Samsung Tizen | `.wgt` unsigned | build CI; certificado Samsung pendente |
| LG webOS | `.ipk` unsigned | build CI; certificado LG pendente |
| Roku | `.zip` de canal | build CI; assinatura/dispositivo pendentes |
| Apple tvOS | `.app.zip` unsigned | build CI; Apple signing pendente |
| Android TV/Google TV | APK leanback | compartilha o APK Android |
| Amazon Fire TV | APK leanback | compartilha o APK Android |

## Procedimento geral

1. Baixe o pacote da release/CI.
2. Verifique o SHA-256.
3. Siga o guia da plataforma em [platforms](../../platforms/tizen.md).
4. Ative o modo desenvolvedor no dispositivo e instale pelo utilitário oficial.
5. Valide navegação por controle remoto, foco, busca, instalação e reprodução.

Sem certificado de loja e dispositivo físico, o pacote é **não validado**, mesmo
que o build automatizado passe.

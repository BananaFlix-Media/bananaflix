# macOS

## Alvos

- **Apple Silicon:** alvo principal; app bundle, ZIP e DMG.
- **Intel:** workflow experimental `macos-intel.yml`; depende de runner Intel
  disponível e das dependências Homebrew x86_64.

## Build

`scripts/build-app.sh` monta o bundle e chama o empacotador DMG quando
`create-dmg` está presente. O workflow instala dependências fixadas, compila e
verifica a arquitetura Mach-O antes de publicar.

## Assinatura e notarização

Requer certificado Developer ID, conta Apple e credenciais de notarização. Sem
esses segredos, o app é não assinado/não notarizado e o Gatekeeper pode bloquear.
Não há App Store nesta versão.

## Dados

Configuração e banco em `~/.config/bananaflix/`; caches/modelos em diretórios de
suporte do usuário. O bundle pode ser substituído por uma atualização, mas os
dados permanecem.

## Validação

- Abrir o app em macOS limpo.
- Testar Gatekeeper, reprodução, rede e atualização.
- Verificar `lipo -info` para a arquitetura esperada.

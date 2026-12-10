# Instalação — macOS

## Requisitos

- macOS compatível com o runner usado no build.
- Apple Silicon para o pacote principal; Intel é experimental.
- Xcode Command Line Tools apenas para compilar.

## App ZIP

1. Baixe `BananaFlix-<versão>-macos-arm64.app.zip`.
2. Extraia e mova `BananaFlix.app` para `/Applications`.
3. Na primeira abertura, use **Abrir** no diálogo do Gatekeeper se o app não
   estiver notarizado.
4. Verifique o SHA-256 contra `SHA256SUMS.txt`.

## DMG

Abra o DMG e arraste o app para Applications. O DMG é um envelope de instalação;
ele não substitui a assinatura/notarização.

## Dados

Configuração, banco, caches e modelos ficam em `~/.config/bananaflix/` e nos
diretórios de suporte do app. Remova-os manualmente para uma reinstalação limpa.

## Limitações

- Assinatura Developer ID e notarização exigem certificado Apple e credenciais
  do proprietário; sem elas o Gatekeeper pode bloquear a abertura.
- Intel depende do workflow experimental `macos-intel.yml`.
- Não há App Store nesta versão.

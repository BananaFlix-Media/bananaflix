# Ambiente local de build

## Estado do host de auditoria

- Linux x86_64, 8 vCPU, ~7.5 GiB RAM.
- Zig 0.17.0 disponível em toolchain local; sem `sqlite3.h` e `libtorrent/version.hpp`
  no sysroot do sistema.
- Android SDK/NDK, Xcode e toolchains de assinatura **não** disponíveis.
- Node 18 local (o site e a extensão exigem Node 22 no CI).
- Sem acesso a certificados Apple/Android/Tizen/webOS/Roku.

## O que foi validado localmente

- `zig build test` com sysroot privado para SQLite: 638/638 passos, 108/108 testes.
- `zig build test-agentic`: passou.
- `zig build test` sem sysroot falha apenas na tradução de `sqlite3.h`.
- Suíte de features: falhas restantes são dependências nativas ausentes, não
  regressões de código.

## O que depende de CI

Android, iOS, TV, Windows ARM64, macOS Intel, empacotamento e assinatura. Os
runners provisionam SDKs, bibliotecas e ferramentas que este host não possui.

## Regra

Não declarar um alvo validado localmente quando ele só foi compilado em runner.
Consulte `docs/quality/LOCAL_RELEASE_READINESS_REPORT.md`.

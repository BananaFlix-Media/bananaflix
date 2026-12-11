# Documentação BananaFlix

Bem-vindo à documentação oficial do **BananaFlix**, o ecossistema multimídia
local-first construído sobre o núcleo **OpalPlayer**. Esta página é o índice
central: comece pela introdução, escolha sua plataforma e aprofunde-se na
arquitetura, API, SDK ou processo de release.

> **Estado:** pré-release. Pacotes existem para validação, mas assinatura,
> lojas e validação em hardware continuam dependendo de credenciais e
> dispositivos externos. Consulte a [matriz de release](release/RELEASE_MATRIX.md)
> antes de distribuir qualquer build.

## Comece aqui

- [Introdução e primeira execução](getting-started/README.md)
- [Guia do usuário](user-guide/README.md)
- [Instalação por plataforma](installation/windows/README.md)
- [Solução de problemas](troubleshooting/README.md)
- [Perguntas frequentes](troubleshooting/FAQ.md)

## Produto

- [Visão do produto](PRODUCT_VISION.md)
- [Requisitos](REQUIREMENTS.md)
- [Roadmap](DEVELOPMENT_ROADMAP.md)
- [Categorias e recursos](user-guide/features.md)
- [Privacidade](privacy/README.md)

## Instalação e plataformas

| Plataforma | Guia |
| --- | --- |
| Windows | [Windows](installation/windows/README.md) |
| Linux | [Linux](installation/linux/README.md) |
| macOS | [macOS](installation/macos/README.md) |
| Android | [Android](installation/android/README.md) |
| iOS/iPadOS | [iOS](installation/ios/README.md) |
| TVs | [TVs](installation/tv/README.md) |

Guias específicos: [Windows](platforms/windows.md), [Linux](platforms/linux.md),
[macOS](platforms/macos.md), [Android](platforms/android.md),
[Android TV](platforms/android-tv.md), [Fire TV](platforms/fire-tv.md),
[iOS](platforms/ios.md), [tvOS](platforms/tvos.md), [Tizen](platforms/tizen.md),
[webOS](platforms/webos.md), [Roku](platforms/roku.md) e
[Raspberry Pi](platforms/raspberry-pi.md).

## Desenvolvimento

- [Ambiente e build](development/README.md)
- [Ambiente local](development/LOCAL_BUILD_ENVIRONMENT.md)
- [Dependências de build](development/BUILD_DEPENDENCIES.md)
- [Preparação local de release](development/LOCAL_RELEASE_PREPARATION.md)
- [Build detalhado](development/BUILD.md)
- [Testes](development/TESTING.md)
- [GitHub Actions](development/GITHUB_ACTIONS.md)
- [Erros e diagnósticos](development/ERRORS_AND_DIAGNOSTICS.md)
- [Processo de release](development/RELEASE.md)
- [Arquitetura técnica](architecture/TECHNICAL_ARCHITECTURE.md)
- [Arquitetura modular](architecture/MODULE_ARCHITECTURE.md)
- [Modelo de dados](architecture/DATA_MODEL.md)
- [ADRs](decisions/ADR/)

## APIs e extensões

- [API local](api/README.md)
- [Autenticação](api/AUTHENTICATION.md)
- [Referência](api/reference/README.md)
- [Erros e limites](api/ERRORS.md)
- [OpenAPI](api/openapi/README.md)
- [WebSocket](api/websocket/README.md)
- [Webhooks](api/webhooks/README.md)
- [SDK Python](sdk/README.md)
- [Plugins e fontes](plugins/README.md)
- [Registro de fontes](sources/README.md)
- [Integrações](integrations/README.md)

## Segurança, licenças e distribuição

- [Modelo de segurança](security/SECURITY_MODEL.md)
- [Integrações e conformidade](security/INTEGRATIONS_COMPLIANCE_AUDIT.md)
- [Modelo de ameaças](security/THREAT_MODEL.md)
- [Política de privacidade](security/PRIVACY_POLICY.md)
- [Licenciamento e atribuição](licensing/LICENSING_AND_ATTRIBUTION.md)
- [Auditoria de terceiros](licensing/THIRD_PARTY_AUDIT.md)
- [Distribuição](distribution/README.md)
- [Toolchains de release](release/RELEASE_TOOLCHAINS.md)
- [Guia de empacotamento](release/PACKAGING_GUIDE.md)
- [Assinatura](distribution/SIGNING.md)
- [Versionamento](distribution/VERSIONING.md)
- [Rollback](distribution/ROLLBACK.md)
- [Releases](releases/README.md)

## Qualidade e operação

- [Estratégia de testes](quality/TESTING_STRATEGY.md)
- [Relatório de testes](quality/TEST_REPORT.md)
- [Matriz de plataformas](quality/PLATFORM_MATRIX.md)
- [Auditoria de documentação](quality/DOCUMENTATION_AUDIT.md)
- [Auditoria do site](quality/WEBSITE_AUDIT.md)
- [Auditoria de branding](quality/BRANDING_AND_DOCUMENTATION_AUDIT.md)
- [Migração do repositório](quality/REPOSITORY_MIGRATION.md)
- [Configurações do repositório](quality/REPOSITORY_SETTINGS.md)
- [Prontidão de release](release/RELEASE_READINESS.md)
- [Matriz de release](release/RELEASE_MATRIX.md)
- [Relatório de workflows](release/WORKFLOW_REPORT.md)
- [Registro de execução](release/EXECUTION-LEDGER.md)
- [Validação de artefatos](release/ARTIFACT_VALIDATION.md)
- [Prontidão local](release/LOCAL_RELEASE_READINESS.md)
- [Relatório local](quality/LOCAL_RELEASE_READINESS_REPORT.md)
- [Auditoria de rebranding completa](quality/COMPLETE_SOFTWARE_REBRANDING_AUDIT.md)
- [Auditoria de documentação original](quality/ORIGINAL_DOCUMENTATION_AUDIT.md)

## Convenções

A documentação usa três estados explícitos:

- **Implementado:** existe código ligado ao produto.
- **Testado:** a suíte relevante passou no ambiente registrado.
- **Validado:** foi exercitado no dispositivo/plataforma alvo.

Planos e limitações nunca são apresentados como recursos prontos. Quando uma
validação depende de certificado, conta de loja ou hardware, o bloqueio exato é
registrado na matriz de release.

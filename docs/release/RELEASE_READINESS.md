# Prontidão de release

Data: 2026-12-10 · Versão: 0.10.0 (pré-release) · Repositório:
`https://github.com/BananaFlix-Media/bananaflix`

## Respostas

| Pergunta | Resposta | Evidência |
| --- | --- | --- |
| O produto está implementado? | Camada BananaFlix e núcleo herdado existem; documentação e workflows foram atualizados. | `src/`, `docs/` |
| OpalPlayer é o núcleo? | Sim; histórico e atribuição preservados. | `git log`, `upstream` |
| Todas as categorias foram revalidadas? | Não; a matriz distingue herdado, testado e validado. | `PLATFORM_MATRIX.md` |
| Todos os clientes obrigatórios compilam? | Desktop/ARM64/TV têm workflows; Android/iOS/TV e builds experimentais dependem das execuções finais. | `WORKFLOW_REPORT.md` |
| Todos os pacotes existem? | Pacotes de CI para Linux/ARM64 e workflows para os demais; nenhuma release completa publicada. | `CI_EVIDENCE.md` |
| Todos os testes passam? | Testes locais do Zig passam; suíte de features tem apenas falhas de dependências nativas ausentes no host local. CI é a autoridade. | `TEST_REPORT.md` |
| Documentação está completa? | Estrutura institucional criada; auditoria em `DOCUMENTATION_AUDIT.md`. | `docs/` |
| Segurança foi auditada externamente? | Não. Modelo/auditoria interna apenas. | `SECURITY_AUDIT.md` |
| Licenças foram verificadas? | Auditoria interna de compatibilidade; revisão jurídica externa não realizada. | `docs/licensing/` |
| Workflows foram aprovados? | Execuções finais em andamento; não declarar sucesso antes do estado terminal. | GitHub Actions |
| Lançamento simultâneo está liberado? | **Não.** | Blockers abaixo |
| O que depende do proprietário? | Certificados Apple/Android/Tizen/webOS/Roku, contas de loja, hardware, secrets, environment e chave do registro. | Blockers |

## Blockers

1. **CI final:** concluir CI, Android, iOS, TV, macOS Intel e Windows ARM64 no
   commit final; corrigir falhas solucionáveis.
2. **Assinatura Apple:** Developer ID/notarização e provisioning iOS/tvOS.
3. **Android release:** keystore e secrets; o APK atual é debug-signed.
4. **TV:** certificados/contas Samsung, LG e Roku; validação em hardware.
5. **Fire TV/Amazon:** conta, assinatura e requisitos da Amazon.
6. **Hardware:** Android, iOS, TVs e Raspberry Pi.
7. **Release environment:** criar `release` com revisor e secrets no novo repo.
8. **Registro:** chave Ed25519 de produção e cerimônia de assinatura.
9. **Lojas:** processos separados do GitHub Release.

## Veredito

**PUBLICAÇÃO CONCLUÍDA COM LIMITAÇÕES EXTERNAS / PRE-RELEASE.** A v0.10.0 foi
publicada como pre-release com 35 assets reais e downloads verificados. Ela não é
uma release estável assinada: Apple/Android/Tizen/webOS/Roku exigem credenciais e
aprovações externas, macOS Intel não foi produzido por timeout do runner, e a
validação física de dispositivos permanece pendente.

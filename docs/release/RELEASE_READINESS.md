# Prontidão de release

Data: 2026-12-12 · Versão: 0.10.1 (publicada) · Repositório:
`https://github.com/BananaFlix-Media/bananaflix`

## Respostas

| Pergunta | Resposta | Evidência |
| --- | --- | --- |
| O produto está implementado? | Camada BananaFlix e núcleo herdado existem; documentação e workflows foram atualizados. | `src/`, `docs/` |
| OpalPlayer é o núcleo? | Sim; histórico e atribuição preservados. | `git log`, `upstream` |
| Todas as categorias foram revalidadas? | Não; a matriz distingue herdado, testado e validado. | `PLATFORM_MATRIX.md` |
| Todos os clientes obrigatórios compilam? | Desktop, ARM64, TV, extensão, SBOM, iOS e Android passaram; o Android precisou de uma repetição por HTTP 429 do Maven Central. | `CI_EVIDENCE.md` |
| Todos os pacotes existem? | Release `v0.10.1` publicada com 37 assets: desktop, ARM64, TV, extensão, SBOM, iOS e Android. Nenhuma loja foi publicada. | `CI_EVIDENCE.md` |
| Todos os testes passam? | CI final `48891793697`: 13/13 jobs verdes; a suíte de features passou. Um crash de GPU sem CUDA foi reexecutado com sucesso. | `CI_EVIDENCE.md` |
| Documentação está completa? | Estrutura institucional criada; auditoria em `DOCUMENTATION_AUDIT.md`. | `docs/` |
| Segurança foi auditada externamente? | Não. Modelo/auditoria interna apenas. | `SECURITY_AUDIT.md` |
| Licenças foram verificadas? | Auditoria interna de compatibilidade; revisão jurídica externa não realizada. | `docs/licensing/` |
| Workflows foram aprovados? | Sim para build/CI; o publish automático precisou de correção e a release v0.10.1 foi montada a partir dos artefatos da mesma tag. | GitHub Actions |
| Lançamento simultâneo está liberado? | **Não para lojas.** A GitHub Release está publicada; assinatura, aprovação e hardware continuam externos. | Blockers abaixo |
| O que depende do proprietário? | Certificados Apple/Android/Tizen/webOS/Roku, contas de loja, hardware, secrets, environment e chave do registro. | Blockers |

## Blockers

1. **CI final:** concluído em `48891793697` (13/13); a run de acompanhamento
   `48911059086` também passou. Android concluído na repetição de `48911563105`.
2. **Assinatura Apple:** Developer ID/notarização e provisioning iOS/tvOS.
3. **Android release:** keystore e secrets; o APK atual é debug-signed.
4. **TV:** certificados/contas Samsung, LG e Roku; validação em hardware.
5. **Fire TV/Amazon:** conta, assinatura e requisitos da Amazon.
6. **Hardware:** Android, iOS, TVs e Raspberry Pi.
7. **Release environment:** criado e aprovado para v0.10.1.
8. **Registro:** chave Ed25519 de produção e cerimônia de assinatura.
9. **Lojas:** processos separados do GitHub Release.
10. **SBOM nativo/proveniência:** tooling adicional pendente; o SBOM atual cobre
    website e extensão.
11. **npm:** quatro avisos moderados transitivos em `svgo`/`css-select` sem
    correção upstream compatível no momento da auditoria.

## Veredito

**PUBLICAÇÃO CONCLUÍDA COM LIMITAÇÕES EXTERNAS.** A v0.10.1 foi publicada como
release pública, Latest e não-prerelease, com artefatos reais, SBOMs CycloneDX e
checksums verificados. Ela não é uma release assinada nem uma publicação em
lojas: Apple/Android/Tizen/webOS/Roku exigem credenciais e aprovações externas,
macOS Intel não foi produzido por timeout do runner, o build Android precisou de
repetição por rate limit do Maven Central e a validação física de dispositivos
permanece pendente. O publish automático falhou apenas na etapa de checksums dos
SBOMs; a release foi montada a partir dos artefatos CI da mesma tag e o workflow
já está corrigido no `main`.

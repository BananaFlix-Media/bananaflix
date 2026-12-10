# Validação de artefatos

## Checklist

- [ ] Nome contém produto, versão, plataforma, arquitetura e formato.
- [ ] Arquivo não está vazio e abre corretamente.
- [ ] Conteúdo esperado (binário, recursos, licenças) está presente.
- [ ] Arquitetura confere (`file`, `lipo`, PE machine, ABI Android).
- [ ] SHA-256 gerado e registrado.
- [ ] Assinatura verificada quando aplicável.
- [ ] Dependências de runtime não incluem DLLs de sistema.
- [ ] Pacote instalável foi testado quando há ambiente.
- [ ] Proveniência: commit, workflow/run, data.
- [ ] Nenhum segredo/caminho pessoal no pacote.

## Evidências

Registre em `docs/quality/CI_EVIDENCE.md` e `docs/release/RELEASE_MATRIX.md`.
Não substitua evidência por declaração.

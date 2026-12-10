# Windows

## Alvos

- **x86_64:** alvo principal (MSI e ZIP portátil).
- **ARM64:** workflow experimental `windows-arm64.yml`; usa MSYS2 CLANGARM64.
  OCR fica desabilitado porque o runtime ONNX fixado para x86_64 não é usado
  nesse alvo. A validação em dispositivo é obrigatória antes de declarar suporte.

## Build x86_64

O workflow de release usa MSYS2 MINGW64, compila libmpv e libtorrent fixados,
empacota o ZIP e gera o MSI com WiX. O build local exige MSYS2 com as mesmas
bibliotecas; consulte [desenvolvimento](../development/README.md).

## Empacotamento

- MSI: instalador WiX.
- ZIP: portátil; mantenha `bananaflix.exe`, `torrent_wrapper.dll` e DLLs juntas.
- EXE instalador separado não é produzido; o MSI é o instalador oficial.
- MSIX não é produzido nesta versão.

## Assinatura

Authenticode é opcional e depende de Azure Trusted Signing ou certificado do
proprietário. Sem segredos, o artefato é não assinado e o SmartScreen pode
avisar. Não declare assinatura sem evidência do pipeline.

## Validação

- Executar o smoke test do runner fora do MSYS2.
- Testar instalação/desinstalação do MSI.
- Testar reprodução, rede e atualização.
- Em ARM64, testar DLL closure e libmpv/libtorrent nativos.

# Instalação — Windows

## Requisitos

- Windows 10/11 x86_64 (build principal).
- Windows 11 ARM64 é experimental; consulte [Windows ARM64](../../platforms/windows.md).
- Espaço livre para cache, banco e mídia local.

## Instalador MSI

1. Baixe `BananaFlix-<versão>-windows-x86_64.msi` da release oficial.
2. Confira o SHA-256 com `SHA256SUMS.txt`.
3. Execute o MSI. Sem certificado de assinatura configurado, o SmartScreen pode
   exibir um aviso; verifique a origem e o hash antes de continuar.
4. Abra BananaFlix pelo menu Iniciar.

## ZIP portátil

1. Extraia o ZIP em uma pasta de sua escolha.
2. Execute `bananaflix.exe`.
3. Mantenha `torrent_wrapper.dll` e as DLLs ao lado do executável.

## Desinstalação

Use **Aplicativos instalados** para o MSI. O ZIP pode ser removido manualmente;
os dados locais ficam no diretório de configuração do usuário e devem ser
removidos separadamente se você quiser apagar histórico e credenciais.

## Limitações

- O pacote x86_64 é o alvo principal.
- Assinatura Authenticode depende de certificado Azure/owner e não está
  configurada neste repositório.
- MSIX não é produzido nesta versão.

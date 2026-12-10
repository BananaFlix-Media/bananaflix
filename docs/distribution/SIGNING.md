# Assinatura

## Estado atual

| Plataforma | Assinatura | Bloqueio |
| --- | --- | --- |
| Windows | Authenticode opcional | certificado/Azure Trusted Signing |
| macOS | Developer ID + notarização | conta/certificado Apple |
| iOS/tvOS | Apple signing | conta/provisionamento |
| Android | keystore de release | keystore e secrets |
| Tizen | certificado Samsung | conta Samsung |
| webOS | certificado LG | conta LG |
| Roku | assinatura de canal | conta Roku |

Sem credenciais, os workflows produzem artefatos **não assinados** e isso deve
ser declarado. Não fabrique certificados nem contorne controles.

## Procedimento

1. O proprietário cria/renova o certificado na plataforma oficial.
2. Armazene em GitHub Secrets/Environment, nunca no repositório.
3. Configure o workflow para assinar apenas quando o segredo existir.
4. Verifique a assinatura no artefato final.
5. Registre o resultado e o fingerprint público no relatório.

Consulte também [SECURITY.md](../../SECURITY.md).

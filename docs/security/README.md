# Segurança

## Documentos

- [Modelo de segurança](SECURITY_MODEL.md)
- [Modelo de ameaças](THREAT_MODEL.md)
- [Política de privacidade](PRIVACY_POLICY.md)
- [Política de reporte](../../SECURITY.md)
- [Auditoria de segurança](../quality/SECURITY_AUDIT.md)

## Princípios

- API local com token e bind loopback por padrão.
- Plugins não confiáveis, com aprovação e permissões explícitas.
- Sem telemetria e sem conta BananaFlix obrigatória.
- Segredos nunca no repositório; use GitHub Secrets/Environments.
- Atualizações verificam checksum quando o pacote oferece essa etapa.
- Assinatura de código é uma camada adicional, não substituta de revisão.

## Limitações

Não houve auditoria externa independente nesta versão. Não afirme que o produto
é “auditado” ou “à prova de falhas”. Relate vulnerabilidades de forma privada
conforme `SECURITY.md`.

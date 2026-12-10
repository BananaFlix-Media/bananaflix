# Rollback

## Release

1. Identifique a versão problemática e o impacto.
2. Não apague a release imediatamente; preserve evidências e checksums.
3. Publique uma versão corretiva `PATCH` quando possível.
4. Se for necessário retirar um binário, marque a release como pré-release ou
   remova o asset específico e registre o motivo.
5. Nunca mova uma tag publicada nem use force push.

## Dados

Migrações de banco devem ser compatíveis ou ter backup. Antes de atualizar,
copie `bananaflix.db` e o diretório de configuração. Se houver corrupção, restaure
o backup e abra uma issue com logs.

## Lojas

Siga o procedimento da loja (rollout phase, suspensão, nova versão). O GitHub
Release não controla o que já foi distribuído por uma loja.

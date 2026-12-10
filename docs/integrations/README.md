# Integrações

## Bibliotecas e servidores

- **Jellyfin:** catálogo e reprodução via API do servidor.
- **Plex:** leitura de bibliotecas com conta/token do usuário.
- **Audiobookshelf:** audiolivros e progresso.
- **Kavita/Komga:** mangás, quadrinhos e bibliotecas de leitura.
- **OPDS:** catálogos de eBooks.
- **SMB/NFS/WebDAV:** pastas de rede suportadas pelo sistema.

Cada integração tem credenciais próprias, armazenadas localmente. O BananaFlix
não opera um servidor de nuvem nem intermedeia o tráfego.

## Metadados

TMDB/TVDB/OMDb são opcionais e sujeitos às chaves e termos de cada serviço. O app
funciona com metadados locais/limitados quando não há chave.

## Dispositivos

Web companion, extensão de navegador, casting e pareamento usam a API local.
Ative o bind em loopback por padrão; LAN exige rede confiável e, idealmente,
HTTPS via proxy.

## Limitações

Integrações de terceiros podem mudar sem aviso. Testes ao vivo dependem de
credenciais e rede; não são executados no CI público por padrão.

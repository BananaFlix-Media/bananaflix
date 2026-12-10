# Introdução e primeira execução

BananaFlix reúne filmes, séries, anime, TV ao vivo, música, rádio, podcasts,
audiolivros, livros, mangás e quadrinhos em um único aplicativo local-first.
O núcleo de reprodução é o **OpalPlayer**; a identidade, a camada de produto, a
API v1, o SDK e os clientes são BananaFlix.

## 1. Escolha a plataforma

- Desktop: [Windows](../installation/windows/README.md),
  [Linux](../installation/linux/README.md) ou
  [macOS](../installation/macos/README.md).
- Celular/tablet: [Android](../installation/android/README.md) ou
  [iOS/iPadOS](../installation/ios/README.md).
- TV: [Tizen, webOS, Roku, tvOS e Android TV](../installation/tv/README.md).

## 2. Instale

Baixe o pacote em [Releases](https://github.com/BananaFlix-Media/bananaflix/releases)
quando houver uma versão publicada e confira o `SHA256SUMS.txt`. Enquanto não
houver release pública, use um build de CI ou compile a partir do código.

No Linux, o AppImage é o caminho mais simples:

```sh
chmod +x BananaFlix-*.AppImage
./BananaFlix-*.AppImage
```

No Windows, instale o MSI ou extraia o ZIP portátil. No macOS, abra o `.app`
(assinatura/notarização podem ser necessárias; consulte a limitação da versão).

## 3. Primeira execução

1. Abra o aplicativo. O banco local é criado em
   `~/.config/bananaflix/bananaflix.db` (Linux/macOS) ou no diretório de dados
   do usuário no Windows.
2. Abra **Configurações → Aparência** e escolha tema claro/escuro e escala.
3. Em **Configurações → Fontes**, habilite apenas as fontes que você tem direito
   de usar. O BananaFlix não inclui catálogo nem fontes habilitadas por padrão.
4. Em **Configurações → Biblioteca**, adicione pastas locais ou conecte Jellyfin,
   Plex, Audiobookshelf, Kavita, Komga ou OPDS.
5. Use a busca universal para consultar todas as fontes habilitadas.
6. Opcional: em **Configurações → Web UI**, ative o acesso em loopback ou LAN e
   pareie o celular pelo QR code.

## 4. Conta e privacidade

O núcleo não exige conta BananaFlix e não envia telemetria. Integrações externas
(Jellyfin, Plex, TMDB, fontes etc.) têm suas próprias políticas. O histórico, as
preferências e as credenciais de integração ficam no banco local; consulte a
[política de privacidade](../security/PRIVACY_POLICY.md).

## 5. Se algo falhar

- Verifique a versão mínima de libmpv/libtorrent na
  [matriz de plataformas](../quality/PLATFORM_MATRIX.md).
- Em Linux, confirme os pacotes de desenvolvimento e o runtime gráfico.
- Em Android/iOS, use o pacote correspondente à arquitetura e permita a
  instalação de fontes desconhecidas apenas para o instalador escolhido.
- Consulte [solução de problemas](../troubleshooting/README.md) e abra uma issue
  com logs, versão e passos de reprodução.

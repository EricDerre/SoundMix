# SoundMix

App de música **gratuito, sem anúncios e offline-first** para **Android e Windows**:

- player estilo Musicolet, com visualizador e equalizador;
- downloader local de YouTube e YouTube Music (yt-dlp rodando no próprio aparelho, sem sites de terceiros);
- reconhecimento de músicas tipo Shazam;
- aba **Studio** para músicos (BPM, tom, afinação, velocidade/tom e separação de instrumentos);
- conversa entre PC e celular pela rede local.

> **Status:** Fase 1, a construção do player. O esqueleto do app já roda no Windows e no Android: ele acha as músicas e toca, com mini-player e controles do sistema. Ainda não é um app para o dia a dia. Veja o [roadmap](docs/roadmap.md).

## Como rodar

Precisa do Flutter 3.50 com o Android SDK e/ou o Visual Studio, para compilar no Windows. Nesta máquina, rode antes `tools/dev-env.ps1`.

```
flutter pub get
flutter run -d windows        # ou: flutter build apk --release
flutter test                  # testes sem som e sem arquivos
```

## Documentação

- [Resumo da pesquisa](docs/00-resumo-pesquisa.md) e [pesquisa por tema](docs/pesquisa/)
- [Decisões de arquitetura (ADRs)](docs/adr/)
- [Spikes da Fase 0](spikes/) — cada um com um `RESULTADOS.md`

## Avisos

- Baixar conteúdo do YouTube viola os Termos de Serviço do YouTube, exceto onde ele mesmo oferece download. O SoundMix é para uso pessoal, e cada pessoa é responsável pelo que baixa.
- O reconhecimento usa uma API **não oficial** do Shazam e pode deixar de funcionar a qualquer momento.
- O SoundMix não é afiliado ao YouTube, Google, Shazam ou Apple.

## Licença

Copyright (C) 2026 Os autores do SoundMix

Este programa é software livre: você pode redistribuí-lo e/ou modificá-lo sob os termos da GNU General Public License, publicada pela Free Software Foundation, na versão 3 da licença ou (a seu critério) em qualquer versão posterior (`GPL-3.0-or-later`). Ele é distribuído na esperança de ser útil, mas **sem nenhuma garantia**. O texto oficial está em [LICENSE](LICENSE).

O reconhecimento de músicas é um porte em Dart do fingerprinting do [SongRec](https://github.com/marin-m/SongRec) (GPL-3.0-or-later).

# SoundMix

App de música **gratuito, sem anúncios e offline-first** para **Android e Windows**: player estilo Musicolet, downloader de YouTube/YT Music (yt-dlp local), reconhecimento tipo Shazam, aba **Studio** para músicos (BPM, tom, afinação, pitch/tempo, stems) e conversa PC ↔ celular.

Antes de mexer em qualquer área, ler o resumo [docs/00-resumo-pesquisa.md](docs/00-resumo-pesquisa.md) e o documento da área em [docs/pesquisa/](docs/pesquisa/). Plano: [docs/roadmap.md](docs/roadmap.md). Decisões: `docs/adr/`.

## Regras do projeto

- **100% gratuito** para desenvolver e para usar: nada de serviço pago, API com cobrança ou período de teste. Serviços externos permitidos: MusicBrainz, Cover Art Archive, AcoustID (chave gratuita), LRCLIB, SponsorBlock, Hugging Face (download de modelos) e a API não oficial do Shazam (sempre com alternativa).
- **Pesquisar e validar antes de implementar** pontos críticos: spike pequeno + ADR em `docs/adr/`.
- Download **só com yt-dlp local**: nunca usar sites ou APIs de conversão de terceiros. Nunca usar cookies/conta Google no downloader.
- Desenvolvimento nesta máquina (Windows 11, Ryzen 7 5800H, GTX 1650, 16 GB).
- **Qualidade de áudio sempre a melhor possível com o que está instalado** (pedido do usuário, 08/12/2026):
  - cada arquivo toca no formato e na taxa (kHz) dele, sem recodificar nem reamostrar no app; o aparelho faz a conversão final que o hardware exige;
  - nada que piore o som para economizar bateria;
  - o nivelamento de volume entre músicas é por ganho fixo (EBU R128, estilo ReplayGain), com proteção de pico, e nunca por compressão dinâmica por padrão, para não achatar a música.
- Conversa e documentação em português (BR); código, identificadores e mensagens de commit em inglês.

## Licença (decidida em 26/11/2026)

- O SoundMix é **GPL-3.0-or-later** ([LICENSE](LICENSE)). Todo arquivo de código novo começa com `// SPDX-License-Identifier: GPL-3.0-or-later` (ou `#` em scripts).
- Só usar dependências com licença compatível: MIT, BSD, Apache-2.0, ISC, Zlib, MPL-2.0, LGPL, GPL-3.0. Nada de GPL-2.0-only, de licenças proprietárias ou de modelos/dados não comerciais (CC BY-NC, CC BY-NC-ND).
- Código portado ou adaptado de outro projeto leva crédito no cabeçalho e no README (ex.: SongRec no reconhecimento).

## Stack

Decidido: Flutter (stable ~3.50 / Dart ~3.14) para Android (minSdk 24) e Windows 10+; yt-dlp com runtime JS (Deno no Windows; QuickJS no Android via `youtubedl-android`).

Motor do player: `mpv_audio_kit` (ADR 0002 — validado no Windows e no Android), atrás da interface `AudioEngine`. No Android, toca com o AAudio em economia de energia (o mesmo caminho de áudio do Musicolet).

Nivelamento de volume (ADR 0007): um segundo mpv, mudo, mede a loudness EBU R128 de cada arquivo com o filtro `ebur128`. O resultado vira um ganho fixo no `volume-gain`, por faixa ou por álbum, com alvo de −18 LUFS e pico até −1 dBTP.

Notificação e tela de bloqueio: o player de mídia do sistema, alimentado pela sessão de mídia, sem permissões extras. O visualizador animado fica só dentro do app (ADR 0005). A tela de bloqueio própria foi validada no spike S7 e fica como opção futura.

Reconhecimento: assinatura do Shazam em Dart, portada do SongRec (ADR 0003; código GPL-3.0), atrás da interface `Recognizer`, com fila offline e respeito ao limite de requisições.

Biblioteca (ADR 0006):
- banco `drift` com o SQLite que o pacote `sqlite3` empacota, e FTS5 para a busca sem acentos;
- estado com Riverpod 3, sem geração de código;
- tags com o `audio_metadata_reader`, atrás da interface `TagReader`;
- músicas pelo MediaStore no Android e por pastas no Windows.

A validar (ver roadmap): `flutter_soloud` + Signalsmith Stretch (Studio), `bonsoir` + `shelf` (sincronização), ONNX Runtime (stems e batidas).

No Flutter 3.50, `package:flutter/material.dart` está obsoleto: usar o pacote `material_ui` (`package:material_ui/material_ui.dart`) no código novo.

## Arquitetura

O app fica na raiz do repositório (`pubspec.yaml`, `lib/`, `android/`, `windows/`), com o identificador `io.github.ericderre.soundmix`.

- `lib/app/` — a moldura: tema, navegação entre as áreas e o lugar do mini-player.
  - No celular, a barra de baixo tem Biblioteca, Fila, Baixar, Reconhecer e Studio, e os Ajustes ficam na engrenagem do topo.
  - No Windows, a barra lateral tem as seis áreas.
- `lib/core/` — tudo que não é tela:
  - `audio/`: `AudioEngine` e `MpvAudioEngine`; a loudness (`loudness.dart`) e o `MpvLoudnessAnalyzer`, que mede cada arquivo;
  - `playback/`: o `QueuePlayer`, com as filas estilo Musicolet:
    - a fila inteira fica no app e no banco;
    - o motor recebe só a anterior, a atual e a próxima;
    - próxima e anterior do sistema chegam como comandos (`autoApplyPlaylistNavigation: false`);
  - `playback/` também tem o `Leveler`, que aplica o ganho do nivelamento na troca de faixa e escolhe o que medir;
  - `db/`: `library.drift`, `AppDatabase` e as migrações;
  - `library/`:
    - `LibrarySource`: MediaStore ou pastas;
    - `TagReader`;
    - a varredura incremental;
    - capas: `CoverExtractor` e `CoverStore`, uma por álbum, em miniaturas de 128 e 512 px;
  - `settings/` e `text/` (ordenação, chave de álbum e busca);
  - `diagnostics/`: o medidor de quadros e as chaves de desenvolvimento;
  - `providers.dart`: os serviços entregues às telas pelo Riverpod.

  Tudo que depende de plataforma ou de biblioteca nativa fica atrás de uma interface, com implementações por plataforma. As interfaces que já existem são `AudioEngine`, `TagReader`, `LibrarySource`, `CoverExtractor` e `LoudnessAnalyzer`; as próximas serão `Downloader`, `Recognizer`, `StemSeparator` e `SyncTransport`. Trocar um motor não pode exigir mexer nas telas.
- `lib/features/<área>/` — telas e estado por área. Hoje: `library`, `player` e `settings`. Depois: `downloader`, `recognition`, `studio` e `sync`.
- `native/` — C/C++ compartilhado via FFI (DSP do Studio etc.); ainda não existe.
- **Android:** o motor do Flutter nasce com o processo (`SoundMixApplication.kt`) e fica guardado. A `MainActivity` só se liga a ele, então a música continua depois do "Voltar" e de tirar o app dos recentes.
- Listas grandes usam `ListView.builder` com linhas leves de altura fixa. Trabalho pesado vai para isolates.

### Comandos

- `dart run build_runner build`: rodar depois de mudar `lib/core/db/library.drift`.
- **Mudou o esquema do banco?**
  1. suba o `schemaVersion`;
  2. rode `dart run drift_dev make-migrations`, que guarda a foto em `drift_schemas/` e gera os passos e os testes;
  3. escreva o passo em `app_database.dart`;
  4. rode `flutter test test/drift`.

  Nunca edite uma foto de versão já lançada.
- **CPU com a tela apagada, por thread:** com o app tocando, rode `PERF_OUT=<pasta> tools/perf/threads.sh`. Para o Musicolet, use também `PERF_PKG=in.krosbits.musicolet PERF_PROC=in.krosbits.musicolet:musicolet`.
- **Chaves de desenvolvimento** (só com `--dart-define=SOUNDMIX_DEV_KNOBS=true`): `adb shell setprop debug.soundmix.audio_buffer_ms 2000` e `debug.soundmix.audio_format s16`. Valem na próxima abertura do app.
- **Desempenho no celular:** compile com `flutter build apk --profile --target-platform android-arm64 --dart-define=SOUNDMIX_FRAME_STATS=true`. Role com `adb shell input swipe` e leia `adb logcat -s flutter | grep "SoundMix quadros"`.
- `flutter test`: testes de lógica e de tela, sem som e sem arquivos.
- `flutter test integration_test -d windows`: o app de verdade com o mpv, lendo a pasta de teste `develop\tmp\s3-media`.
- `flutter run -d windows` e `flutter build apk --release --target-platform android-arm64`.

## Ambiente desta máquina

- Ferramentas ficam em `%USERPROFILE%\develop\`: `flutter\` (3.50.1), `android-sdk\`, `pub-cache\`, `tools\yt-dlp\` (yt-dlp + Deno), `tools\quickjs\`. Android Studio em `%LOCALAPPDATA%\Programs\Android Studio` (JBR = JDK 25).
- Repositório: https://github.com/EricDerre/SoundMix (privado por enquanto). GitHub CLI em `tools\gh\` (login feito); o git deste repositório usa o `gh` como gerenciador de credenciais (configuração local). Push só quando o usuário pedir.
- **Antes de qualquer comando Flutter/Android/yt-dlp:** `. .\tools\dev-env.ps1` (PowerShell) ou `source tools/dev-env.sh` (Git Bash).
- Os spikes (testes de validação) ficam em `spikes/`, cada um com um `RESULTADOS.md`. A raiz do app exclui `spikes/` da análise.

## Armadilhas conhecidas

- **O app Claude roda isolado (MSIX):** o que for gravado em `%APPDATA%`/`%LOCALAPPDATA%` (novas pastas) e no registro/variáveis de ambiente do usuário vai para uma área privada do app (`AppData\Local\Packages\Claude_pzs8sxrjxfjjc\LocalCache`), invisível fora dele. Nunca instalar SDKs ou caches no AppData a partir daqui; usar `%USERPROFILE%\develop\`. Para o usuário enxergar as ferramentas fora do Claude, ele roda `tools/setup-user-env.ps1` num terminal normal.
- Dentro do app Claude, o Gradle falha com `Unable to establish loopback connection` (`Invalid argument: connect`): o Java não consegue criar sockets AF_UNIX na pasta temporária virtualizada. O `dev-env` resolve com `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=%USERPROFILE%\develop\tmp`. Forçar IPv4 não resolve.
- `sdkmanager --licenses` não recebe respostas por pipe no PowerShell: usar Git Bash com `yes |`.
- Mensagens de commit com aspas duplas quebram no PowerShell 5.1: usar `git commit -F arquivo`.
- **Celular de teste:** POCO X5 5G (Xiaomi, HyperOS 1.0, Android 14, Snapdragon 695, 8 GB, arm64). `adb install` exige "Instalar via USB" nas opções do desenvolvedor e um toque em "Instalar" no celular a cada instalação; toques simulados (`input`) exigem "Depuração USB (configurações de segurança)".
- No Android, pastas criadas pelo `adb` dentro de `Android/data/<pacote>` pertencem ao "shell" e o app não consegue acessá-las: deixar o app criar a pasta (`getExternalFilesDir`) e colocar os arquivos de entrada em `Música/` (com `READ_MEDIA_AUDIO`/`READ_MEDIA_VIDEO`).
- O Flutter ignora `dart_entrypoint_args` vindos de intents externas (`isIntentSelfSent`): nos spikes, a `MainActivity` lê o extra `s3args` (`am start ... --es s3args "--mode=all ..."`).
- No Git Bash, `adb shell` com caminhos `/storage/...` precisa de `MSYS_NO_PATHCONV=1`; programas Windows (Python, e o próprio `adb install`/`adb push` com arquivos locais) então precisam de caminhos via `cygpath -w`. Para copiar arquivos com espaço no nome, use `adb exec-out "cat '<caminho>'" > arquivo`. `python -I` ignora `PYTHONIOENCODING`: use `sys.stdout.reconfigure(encoding='utf-8')`.
- **youtubedl-android:** exige `packaging.jniLibs.useLegacyPackaging = true`, permissão `INTERNET` no manifesto principal e regras `-keep` do R8 para `com.yausername.**` e Jackson (sem elas, o release falha com `ExceptionInInitializerError`).
- Configurações do yt-dlp com acentos precisam de `# coding: utf-8` na primeira linha (no Windows ele lê em cp1252).
- Celular bloqueado = instalação pelo adb cancelada ("Install canceled by user"): o usuário precisa estar com o celular desbloqueado para tocar em "Instalar".
- O Java 8 está no PATH: o Gradle precisa de JDK 17+ (o `dev-env` aponta `JAVA_HOME` para o JBR do Android Studio).
- O yt-dlp precisa de runtime JS para o YouTube (Deno/QuickJS); sem ele os formatos somem ou o download é estrangulado.
- A notificação de mídia do Android não anima visualizador. Visualizador fora do app exigiria tela de bloqueio própria, papel de parede animado ou sobreposição (decidido: só no app, ADR 0005).
- **HyperOS:** em apps instalados fora da loja, vêm negados por padrão:
  - "Aparecer sobre outros apps";
  - a notificação de tela cheia;
  - as permissões próprias da Xiaomi `MIUIOP(10020)` ("Mostrar na tela de bloqueio") e `MIUIOP(10021)` ("Abrir novas janelas em segundo plano").

  Para testar, o adb muda as permissões da Xiaomi com `appops set <pacote> 10020 allow`.
- No HyperOS, `cmd media_session volume --set` muda o volume do dispositivo "default", e não o do alto-falante (o `--get` lê o do alto-falante). Em testes, mudar o volume pelas teclas (`input keyevent KEYCODE_VOLUME_UP/DOWN`) e conferir no `dumpsys audio` (STREAM_MUSIC, `2 (speaker)`).
- O HyperOS encerra processos em segundo plano que gastam mais de 2% de CPU em 25 min com a tela apagada (`ScreenOffCPUCheckKill`): o player pausado precisa ficar quieto.
- No HyperOS, tirar dos recentes o app sem tocar encerra o processo (`am_kill` com `SwipeUpClean`). A medição da biblioteca para e recomeça na próxima abertura.
- Teste de bateria pelo cabo mede tempo de CPU, não energia: no cabo, o celular não dorme (o repouso já gasta ~53% de um núcleo), e o `batterystats` não estima mAh neste celular.
- O MediaStore classifica `.webm` como vídeo: um app que lê arquivos `.webm` precisa de `READ_MEDIA_VIDEO` (sem ela, `EACCES`). O downloader grava `.opus`.
- O microfone embutido do notebook (Windows/Realtek) corta música em volume moderado (supressão de ruído). Para reconhecer o que toca no PC, usar o áudio interno (WASAPI loopback).
- O pedido de "Instalar via USB" no celular expira sozinho em ~15 s sem toque ("Install canceled by user"): só instalar com o usuário segurando o celular. O celular tem bloqueio seguro (PIN/digital): testes que apagam a tela precisam que o usuário desbloqueie entre os ciclos.
- Separação de stems é pesada (modelos de 136–300 MB, ~2 GB de RAM): PC por padrão; modelos baixados sob demanda.
- "Melhor qualidade" = fluxo original (Opus/AAC) remuxado, nunca recodificado para MP3.
- **Rolagem no Android: medir com toques de verdade** (`adb shell input swipe`).
  - A rolagem automática (`animateTo`) não dispara a aceleração do processador ao tocar ("touch boost") e sai 4–6× mais lenta.
  - O app Flutter fica a 60 Hz no HyperOS.
  - Em listas longas, usar uma linha própria leve: no POCO X5, o `ListTile` levou ~16 ms por quadro só para desenhar.
- **`audio_metadata_reader` 1.8.1:**
  - usar o `readAllMetadata` e mapear cada formato, porque o `readMetadata` põe o TPE2 do MP3 (artista do álbum) como artista;
  - um número inválido numa tag Vorbis (ex.: `TRACKNUMBER=NA`) faz o arquivo inteiro falhar;
  - não lê o `aART` do M4A;
  - o gravador não grava Ogg/Opus/WebM, e não avisa.
- O `path_provider_android` usa o plugin `jni`: o primeiro build Android instala sozinho o CMake 3.22.1 no SDK.
- **Testes de tela com o drift:**
  - feche o banco com `await tester.runAsync(db.close)`; um `await db.close()` direto no teste trava;
  - use `pumpAndSettle` com limite curto, porque uma barra de progresso sem fim faz ele esperar 10 minutos;
  - se um `flutter test` for interrompido, sobra um `flutter_tester.exe` segurando o `build\native_assets\windows\sqlite3.dll`, e o teste seguinte falha ao apagar o arquivo. Encerre o processo.
- O `drift` exporta `isNull`/`isNotNull`, que conflitam com os do `flutter_test`: nos testes, use `import 'package:drift/drift.dart' hide isNull, isNotNull;`.
- O drift cria uma classe de dados para cada tabela (`album_covers` → `AlbumCover`). Não dê esse nome a widgets: a capa na tela é `AlbumArt`.
- O banco de teste que o `SchemaVerifier` do drift monta não cria os gatilhos. Para um teste de migração fiel, recrie-os a partir da foto em `drift_schemas/` (ver `test/drift/app_database/migration_test.dart`).
- No Riverpod 3, `ProviderListenable` e outros tipos avançados vêm de `package:flutter_riverpod/misc.dart`.
- O Flutter 3.50 tem um `RepeatMode` próprio (do `RepeatingAnimationBuilder`). O modo de repetir da fila é `QueueRepeat`.
- **Testes de tela com o `QueuePlayer`:**
  - rode a fila no relógio de mentira do teste (sem `runAsync`), e avance com `tester.pump(...)` em vez de esperar com `await`: o drift usa timers por dentro;
  - no fim, chame `queue.dispose()` para cancelar o timer que salva o ponto.
- O `ReorderableListView` do Flutter 3.50 usa `onReorderItem`, que já entrega o índice de destino ajustado. O `onReorder` está obsoleto.
- **`mpv_audio_kit`:**
  - o `completed` só vale no fim da última faixa da lista, não entre faixas;
  - o botão de tocar/pausar deve seguir o `playWhenReady`, que não pisca enquanto a faixa carrega;
  - os fluxos (`stream.*`) repetem o último valor para quem começa a escutar: ao abrir um arquivo, o `completed` ainda chega `true`, do anterior. Só vale um `true` depois de um `false`;
  - a medição de loudness nativa (`stream.loudnessScan`) é uma só por processo: se o player principal carrega um arquivo no meio dela, o resultado sai com a loudness desse arquivo, sem aviso. Por isso o app mede com um player à parte e o filtro `ebur128` (ADR 0007);
  - os picos do `ebur128` em `af-metadata` vêm lineares (1,0 = fundo de escala), não em dB;
  - o log do FFmpeg é global no processo: o mpv entrega as mensagens `ffmpeg/*` de todas as instâncias à primeira criada (o player principal). Um arquivo estragado gera um erro por quadro de áudio, e o `logLevel` do outro player não muda isso. Não imprima todo `LogError`.
- Depois de atualizar um plugin com código Kotlin (ex.: `mpv_audio_kit` 0.8.0 → 0.8.1), o build Android pode falhar com "Unresolved reference" a classes do próprio plugin. É o cache incremental do Kotlin, ainda da versão antiga: apague `build/<plugin>` (ex.: `build/mpv_audio_kit`) e compile de novo.
- **Bateria (etapa 5, 08/12/2026):**
  - um buffer de áudio maior não reduz as acordadas do mpv no Android, porque o AAudio puxa o áudio no próprio ritmo (~20/s);
  - a saída em 16 bits também não reduz o audioserver;
  - o que ainda custa ~3,7% com a tela apagada é a posição que o `mpv_audio_kit` repassa ao Dart.
- O Android cancela a autorização do adb depois de uns dias sem uso: o celular aparece como `unauthorized` até o usuário tocar em "Permitir" no pedido de depuração USB.
- **Capas no Android:**
  - ler `cover.jpg` da pasta exigiria `READ_MEDIA_IMAGES`, então lá só vale a capa embutida;
  - extrair em Dart puro custa ~0,65 s por álbum em cada isolate, ou seja, 20–27 s para 163 álbuns na primeira vez.
- Nem todo arquivo do projeto segue o `dart format`: formatar um arquivo inteiro reescreve linhas que você não mudou. Formate à mão só o trecho novo.
- O `debugPrint` do Flutter solta no máximo 12 KB/s e segura o resto na fila. Numa enxurrada de linhas, as seguintes saem com minutos de atraso, e o horário do logcat deixa de valer para medir tempo.
- **A biblioteca do celular tem arquivos estragados:**
  - 8 vazios (0 bytes);
  - 15 `.m4a` de um app de download, com o MP4 fragmentado mal finalizado. O MediaStore fica sem a duração deles.

  Ver ADR 0007.

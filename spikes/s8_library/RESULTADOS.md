# Spike S8 — biblioteca e banco

**Status:** ✅ Windows · ✅ Android (POCO X5 5G, com a biblioteca real do celular) — 27/11/2026 · decisões no [ADR 0006](../../docs/adr/0006-biblioteca-banco-tags.md)

Valida as escolhas da Fase 1 que ainda não tinham teste:
- leitura de tags em Dart puro com o [`audio_metadata_reader`](https://pub.dev/packages/audio_metadata_reader) 1.8.1 (MIT);
- banco [`drift`](https://pub.dev/packages/drift) 2.35.4 com o SQLite que o pacote `sqlite3` 3.9.2 empacota (SQLite 3.54.1, com FTS5);
- Riverpod 3.5 sem geração de código;
- no Android, a lista de músicas do MediaStore.

## Como rodar

O app tem quatro modos, cada um grava `s8_<modo>.json` em `--out` e fecha. Sem `--mode`, ele abre a lista.

| Modo | O que mede |
|---|---|
| `tags` | Tags dos arquivos de `--media`, em 1 e em 4 isolates, com e sem capa. Depois grava tudo num banco vazio. |
| `db` | 20 mil faixas fictícias (`--n`): inserção, consultas, busca sem acento, atualização e remoção de 1.000 faixas. |
| `ui` | Lista de 20 mil faixas: tempo até aparecer, quadros de uma rolagem de 10 s e de 40 saltos. |
| `mediastore` | Só no Android: lista do MediaStore e tags dos arquivos de `Music/SoundMixTest`. Com `--all-library`, lê a biblioteca inteira. |
| `all` | `tags` + `db` (+ `mediastore` no Android). |

Windows, com o build de perfil para os tempos de quadro serem reais:
```
flutter build windows --profile
build\windows\x64\runner\Profile\s8_library.exe --mode=all
build\windows\x64\runner\Profile\s8_library.exe --mode=ui
```

Ferramenta de tags (Dart puro): `dart run tool/tags_tool.dart check <pasta>` mostra os campos de cada arquivo. `dart run tool/tags_tool.dart fixtures <origem> <destino>` cria cópias com tags conhecidas, com artista e artista do álbum diferentes.

Android:
```
flutter build apk --profile --target-platform android-arm64
adb install build\app\outputs\flutter-apk\app-profile.apk
adb shell pm grant dev.soundmix.spike.s8_library android.permission.READ_MEDIA_AUDIO
adb shell am start -n dev.soundmix.spike.s8_library/.MainActivity --es s8args "--mode=all"
```
O resultado fica em `Android/data/dev.soundmix.spike.s8_library/files/s8-out`. Nos testes com a biblioteca real, o JSON só tem contagens e tempos, nunca nomes de arquivos.

## Resultados no Windows — 27/11/2026

Ryzen 7 5800H, build de perfil, monitor de 144 Hz.

### Banco: 20 mil faixas fictícias

São 1.725 álbuns e 947 artistas, com palavras acentuadas.

| Operação | Tempo |
|---|---|
| Inserir as 20 mil (um lote) | 1,07 s |
| Carregar todas na memória, em ordem de título | 0,21 s |
| Lista de álbuns · artistas · pastas | 29 · 19 · 3 ms |
| Faixas de um álbum | 0,2 ms |
| Busca "cora" · "sol lua" · sem resultado | 2,8 · 1,5 · 0,2 ms |
| Atualizar 1.000 · apagar 1.000 | 46 · 49 ms |
| Tamanho do arquivo | 13,6 MB |

- **Busca sem acentos e sem maiúsculas:** o índice FTS5 usa `unicode61 remove_diacritics 2`. "joao" achou as 935 faixas de "João", "CORACAO" as 1.776 de "coração", e "acai" e "sertão" também bateram com a contagem esperada.
- **FTS5 consistente:** depois de atualizar e apagar faixas, o índice passou na verificação de integridade. Os gatilhos mantêm o índice em dia sem duplicar o texto (`content='tracks'`).
- **Ordenação:** fica numa chave calculada no Dart (minúsculas, sem acentos e sem pontuação no começo). O `NOCASE` do SQLite só entende A–Z.

### Lista: 20 mil faixas com Riverpod

A lista usa `ListView.builder` com altura fixa e o `ListTile` padrão.
- Os dados chegam em 0,26 s e o primeiro quadro sai em 0,28 s.
- **Rolagem contínua de 10 s:** 1.443 quadros. Montagem do quadro: 4,4 ms na mediana e 6,9 ms no p99. Desenho: 1,8 ms no p99. Só 9 quadros passaram do limite de 6,9 ms (144 Hz), e nenhum passou de 16 ms.
- **40 saltos**, como arrastar a barra de rolagem: nenhum quadro passou do limite.

### Tags: 58 arquivos de teste

São os arquivos dos spikes S2, S3 e S4 mais as cópias com tags conhecidas.

| | 1 isolate | 4 isolates |
|---|---|---|
| Por arquivo, sem capa | 3,5 ms | 1,5 ms |

Os 58 arquivos com capa levaram 63 ms no total, com 4 isolates.

- **Opus é o formato mais lento:** 13,5 ms por arquivo, contra 0,3–3,6 ms nos outros.
  - O motivo: a capa embutida vem em base64 dentro do pacote de tags (~230 kB). O leitor percorre o pacote inteiro mesmo sem pedir a imagem; só pula a decodificação.
  - Esses números vêm da primeira leitura, a mais fria. Na segunda, com 4 isolates, ficou em 8 ms.
- **Arquivos do yt-dlp (.opus):** título, artista, álbum, artista do álbum, ano, nº da faixa e capa saíram certos.
- **Cópias com tags conhecidas:**
  - FLAC e MP3 trazem todos os campos gravados. O gravador do pacote não grava o nº do disco nem a letra, então a leitura desses dois só fica conferida no código e na biblioteca real.
  - M4A não traz o artista do álbum.
  - Opus e WebM não foram regravados (ver abaixo).

### Problemas no `audio_metadata_reader` 1.8.1

1. **MP3:** o `readMetadata` usa o TPE2 (artista do álbum) como artista. Numa coletânea, todas as faixas sairiam como "Vários Artistas". **Contornado** no spike: ele usa o `readAllMetadata` e mapeia cada formato (TPE1 = artista, TPE2 = artista do álbum).
2. **M4A:** o pacote não lê o artista do álbum (`aART`).
3. **Opus e FLAC:** um número inválido numa tag derruba o arquivo inteiro. Os campos afetados são nº da faixa, total de faixas, nº do disco e total de discos, lidos com `int.parse`.
   - Exemplo real: `TRACKNUMBER=NA`, que o nosso downloader gravava antes da correção do S1.
   - O ID3 do MP3 usa `tryParse` e não tem esse problema.
4. **Gravação**, para o futuro editor de tags:
   - não grava Ogg/Opus nem WebM, e não avisa: o `updateMetadata` termina sem erro;
   - não grava o nº do disco nem a letra;
   - no ID3v2.4, grava o ano em TYER, que é do ID3v2.3.

### Outras observações

- O build do Android instalou sozinho o CMake 3.22.1 no SDK (`develop\android-sdk\cmake`). Quem pede é o plugin `jni`, que o `path_provider_android` agora usa.
- APK de perfil arm64: 34 MB. O SQLite empacotado ocupa 1,7 MB.

## Resultados no Android — 27/11/2026

POCO X5 5G (HyperOS 1.0/Android 14, Snapdragon 695), build de perfil. A tela ficou a 60 Hz para o app: o celular chega a 120 Hz, mas o HyperOS deu 60 Hz e o Flutter não pede mais.

### Biblioteca real (com autorização; o resultado só tem contagens e tempos)

**MediaStore:** 402 arquivos de áudio, incluindo os de teste. São 218 M4A, 159 MP3, 19 Opus, 4 FLAC e 2 WAV. A consulta levou 33 ms, ou 46 ms contando a passagem pelo canal até o Dart.

**Tags dos 402**, lidas pelo caminho do arquivo (passando pelo FUSE):

| Leitura | Total | Por arquivo |
|---|---|---|
| Primeira, fria, 1 isolate | 12,6 s | 31 ms |
| Segunda, já no cache, 4 isolates | 1,0 s | 2,6 ms |
| Com as capas, 4 isolates | 1,8 s | — |

- As capas: 273, com 294 kB em média.
- Por formato, na primeira leitura: M4A 39 ms, Opus 25 ms, MP3 17 ms, FLAC 7,5 ms, WAV 6,6 ms.
- **Falhas: 9 de 402 (2,2%).**
  - 7 são Opus. No celular, 8 arquivos `.opus` têm `TRACKNUMBER=NA`: um é a cópia de teste que eu copiei para o celular, e os outros provavelmente foram baixados pelo S2 antes da correção do S1.
  - 2 são M4A, de causa não identificada.
- **Campos nos MP3** (157): 153 com título, 152 com artista, 153 com álbum e 152 com capa. Nenhum tem artista do álbum, ano, nº da faixa ou gênero. São os arquivos que não trazem essas tags: nas cópias de teste, esses campos foram lidos certos.
- **Campos nos M4A** (220): 138 com título, 137 com artista, 114 com álbum e 114 com capa.
  - 25 ficaram sem duração. O MediaStore tem a duração deles.
  - 77 dos 235 M4A do celular são fragmentados (`moof`), um formato em que o leitor costuma não achar a duração.
- Arquivos `.webm` não aparecem: o MediaStore os classifica como vídeo, e o app sem `READ_MEDIA_VIDEO` nem os enxerga.
- Pasta de teste (29 arquivos): 24,7 ms por arquivo num isolate e 7,6 ms com 4. O MP3 de teste confirmou o artista (TPE1) e o artista do álbum (TPE2) também no celular.

### Banco: 20 mil faixas fictícias

| Operação | Celular | PC |
|---|---|---|
| Inserir as 20 mil | 1,83 s | 1,07 s |
| Carregar todas na memória | 0,40 s | 0,21 s |
| Álbuns · artistas · pastas | 32 · 17 · 7 ms | 29 · 19 · 3 ms |
| Faixas de um álbum | 1,6 ms | 0,2 ms |
| Busca "cora" · "sol lua" · sem resultado | 13,7 · 7,5 · 1,6 ms | 2,8 · 1,5 · 0,2 ms |
| Atualizar 1.000 · apagar 1.000 | 77 · 95 ms | 46 · 49 ms |

No celular, a busca sem acentos achou tudo o que devia, e o FTS5 passou na verificação de integridade.

### Lista: 20 mil faixas

Os dados chegam em ~0,5 s e o primeiro quadro sai logo depois.

**Rolagem automática não serve para medir no celular.** Sem toque na tela, o Android não acelera o processador (o "touch boost"). Com a rolagem automática (`animateTo`), montar cada quadro levou 14,6 ms na mediana e cada salto ~52 ms. Com toques de verdade, caiu para 2,4 ms.

O teste que vale usa toques de verdade: 12 arrastadas com `adb shell input swipe` em 20 s.

| Linha da lista | Quadros | Montar p50 · p90 · p99 | Desenhar p50 · p90 · p99 | Acima de 16,7 ms |
|---|---|---|---|---|
| `ListTile` padrão (com `CircleAvatar`) | 1.032 | 2,4 · 3,3 · 4,3 ms | 16,3 · 17,8 · 20,5 ms | **395** |
| Linha leve própria | 1.033 | 1,8 · 2,4 · 3,1 ms | 2,5 · 2,9 · 3,8 ms | **0** |

- A linha leve tem o mesmo conteúdo: quadrado da capa, título, artista · álbum e duração. O `ListTile` custa ~6× mais para desenhar.
- No Windows, a linha leve também ganhou: rolagem a 144,6 quadros/s, sem nenhum quadro perdido, e montagem de 3,0 ms contra 4,4 ms.
- Depois das medições no celular, o spike ganhou a métrica de quadros perdidos (`droppedFrames`). Ela usa o intervalo entre o início de quadros seguidos e já foi validada no Windows. Só vale para animação contínua, não para os saltos. Fica para as medições da Fase 1.

## Conclusões

1. **Banco:** `drift` com o SQLite empacotado (3.54, com FTS5) é rápido o bastante nas duas plataformas. No celular, a busca em 20 mil faixas leva até 14 ms e a lista de álbuns 32 ms.
2. **Estado:** Riverpod 3 sem geração de código funcionou com as consultas reativas do drift (`watch`) e com a busca (`FutureProvider`).
3. **Tags:** o `audio_metadata_reader` é rápido, mas frágil.
   - Leitor: 2,2% dos arquivos reais falharam, o M4A fica sem artista do álbum e às vezes sem duração.
   - O que fazer: o app guarda a faixa mesmo assim e usa o MediaStore como reserva no Android.
   - Também vale propor as correções ao autor.
4. **Primeira varredura:** no celular, a leitura fria passa por ~31 ms por arquivo; uma biblioteca de 5 mil faixas levaria minutos num isolate só.
   - Ela roda em segundo plano, com 4 isolates e gravando em lotes, mostrando o progresso.
   - Depois, só os arquivos novos ou alterados.
5. **Listas:** usar linhas leves próprias, não o `ListTile`, e medir sempre com toques de verdade.

## Para a Fase 1

- Pedir 120 Hz no Android, onde o sistema deixar, e medir de novo.
- Medir a varredura fria com 4 isolates. O spike só mediu a fria com 1 isolate.
- Achar a causa das 2 falhas em M4A, com arquivos de teste próprios.

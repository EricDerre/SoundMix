# Spike S2 — Downloader no Android (yt-dlp no próprio celular)

**Data:** 26/11/2026 · **Status:** ✅ validado no POCO X5 5G (HyperOS 1.0, Android 14, Snapdragon 695)

## O que foi testado

- App Flutter com a biblioteca **youtubedl-android 0.18.1** (`io.github.junkfood02.youtubedl-android:library` e `:ffmpeg`): Python 3.12 + yt-dlp + FFmpeg 7.1.1 + **QuickJS** embutidos. A biblioteca já passa `--js-runtimes quickjs:<libqjs.so>` e o caminho do FFmpeg em toda execução.
- Toda a bateria roda em Kotlin (`Spike.kt`), disparada pelo adb com o extra `s2args`. Mesma configuração de download validada no S1 (Opus original, tags corrigidas, capa quadrada).
- 20 faixas: o álbum *Walkerworld* (10) e 10 faixas avulsas de 6 artistas.

## Resultados

| Item | Resultado |
|---|---|
| Inicialização da biblioteca | 1,7 s |
| Atualização do yt-dlp dentro do app (canal stable) | ✅ 0,75 s → **2026.11.23** (a embutida era de nov/2025) |
| Runtime JS | ✅ **QuickJS 2025-04-26** (já tem as otimizações de velocidade); `[jsc]` ativo |
| Extração (só metadados), 1 chamada por faixa | ~15 s por faixa, **com ou sem cache** (o gargalo é CPU: Python + QuickJS, não rede) |
| Download, 1 chamada por faixa | ✅ 5/5, **~21 s por faixa** |
| Álbum inteiro numa chamada | ✅ 10/10 em 186 s (**~18,7 s por faixa**) |
| Lote de 5 URLs numa chamada | ✅ 5/5 em 91 s (**~18,2 s por faixa**) |
| **Total** | ✅ **20/20 faixas**, 68 MB, Opus 48 kHz |
| Tags e capa (conferidas no PC) | ✅ título, artista(s), álbum, ano, nº da faixa, artista do álbum; capa 720×720 embutida (mutagen e FFmpeg da biblioteca funcionam) |
| Tamanho do APK (arm64) | **61,0 MB** sem R8 (58,1 MB com R8) — o downloader soma ~34–37 MB aos 24 MB do player |

Comparação: no PC com Deno, ~11–12,7 s por faixa; no celular, ~18–21 s (QuickJS + Python em ARM). Uma playlist de 50 faixas leva ~15 min no celular.

## Problemas encontrados e soluções

| Problema | Solução |
|---|---|
| `ExceptionInInitializerError` ao iniciar no build release | O R8 (minificação do release) quebra a biblioteca, que usa Jackson por reflexão. No spike: `isMinifyEnabled = false`. No app final: regras `-keep` para `com.yausername.**` e Jackson |
| Binários (Python, QuickJS) precisam rodar do `nativeLibraryDir` | `packaging.jniLibs.useLegacyPackaging = true` no Gradle |
| Release sem internet | O manifesto principal do Flutter não tem `INTERNET`; adicionar |
| `track=NA` em faixas avulsas | Usar `%(playlist_index|)s` no `--parse-metadata` (ou o app grava as tags) |
| `/` em títulos vira `⧸` (U+29F8) no nome do arquivo | Comportamento do yt-dlp; tratar na exibição |
| Primeiro resultado da busca do YT Music às vezes é outra versão (coletânea, cover) | Para "baixar esta música", usar o link do YouTube Music devolvido pelo Shazam ou casar artista + título + duração |
| `libpython.zip.so` etc. geram avisos do `llvm-strip` | Inofensivo (são zips com nome `.so`) |

## Riscos que continuam

- A `youtubedl-android` está parada desde nov/2025 → manter um fork se precisar de correções (ela é GPL-3.0, compatível).
- O YouTube pode mudar: a atualização do yt-dlp dentro do app funcionou e é obrigatória.
- Issue aberta #371 (QuickJS lento para carregar): no POCO X5 o custo total por faixa foi aceitável.

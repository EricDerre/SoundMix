# 02 — Downloader (YouTube / YouTube Music)

## Conclusão

É viável e gratuito com o **yt-dlp rodando localmente** nas duas plataformas, sem nenhum site intermediário. Mas é a parte **mais frágil** do projeto: o YouTube muda as proteções com frequência e, desde o **yt-dlp 2025.11.12**, o suporte ao YouTube exige um **runtime JavaScript externo** para resolver os desafios de assinatura e do parâmetro "n" (scripts EJS). Sem runtime, o yt-dlp avisa que o modo está obsoleto, alguns formatos podem faltar e o download pode ser estrangulado (~50 KB/s).

Runtimes aceitos pelo yt-dlp (wiki EJS, jul/2026):

| Runtime | Versão mínima | Ligado por padrão? | Observação |
|---|---|---|---|
| Deno | 2.3.0 | **Sim** (recomendado) | Roda sem acesso a disco nem rede |
| Node | 22.0.0 | Não (`--js-runtimes node`) | Permissões parcialmente restritas |
| Bun | 1.2.11–1.3.14 | Não | Obsoleto |
| QuickJS / QuickJS-NG | 2023-12-9 / qualquer | Não (`--js-runtimes quickjs:<caminho>`) | Versões anteriores a QuickJS 2025-4-26 / QuickJS-NG 0.12.0 podem levar **minutos** |

Os scripts EJS já vêm dentro dos executáveis oficiais (inclusive o binário zipimport); instalações via pip precisam de `yt-dlp[default]`.

## Validação prática (spike S1, 26/11/2026)

Detalhes em [`spikes/s1-ytdlp-windows/RESULTADOS.md`](../../spikes/s1-ytdlp-windows/RESULTADOS.md).
- ✅ yt-dlp 2026.11.23 + Deno 2.9.8: o Deno é detectado sozinho quando está ao lado do `yt-dlp.exe`.
- ✅ Melhor áudio do YT Music = formato 251 (Opus ~141 kbps, 48 kHz), copiado sem recodificar; ~11 s por faixa avulsa, ~12,7 s por faixa em álbum (com pausas).
- ✅ Metadados completos (faixa, artistas, álbum, ano/data de lançamento, capa quadrada 544×544).
- ⚠️ As tags padrão vêm erradas (data do upload, descrição gigante, sem nº de faixa, capa 16:9) → corrigido com [`yt-dlp-soundmix.conf`](../../spikes/s1-ytdlp-windows/yt-dlp-soundmix.conf); no app, as tags serão gravadas pelo SoundMix.
- ⚠️ Custo do runtime JS por faixa: Deno ~5,5 s · **QuickJS ~11 s** · nenhum ~3,7 s (hoje ainda baixa, com aviso).

## Validação no Android (spike S2, 26/11/2026)

Detalhes em [`spikes/s2_ytdlp_android/RESULTADOS.md`](../../spikes/s2_ytdlp_android/RESULTADOS.md) e [ADR 0004](../adr/0004-downloader-android.md).
- ✅ `youtubedl-android` 0.18.1 no POCO X5 5G: yt-dlp atualizado no app para 2026.11.23, QuickJS 2025-04-26 ativo, **20/20 faixas** baixadas com tags e capa 720×720.
- ⏱️ ~21 s por faixa uma a uma; ~18,5 s por faixa em lote (álbum ou lista numa chamada).
- ⚠️ APK arm64 de ~58–61 MB; o R8 quebra a biblioteca sem regras `-keep`.

## Windows

- `yt-dlp.exe` oficial + `deno.exe` + `ffmpeg`, chamados como processo filho (`Process.start`), lendo o progresso linha a linha (`--newline`, `--progress-template`) e os metadados em JSON (`-J` / `--print`).
- Atualização pelo próprio app (`yt-dlp -U`, canal stable ou nightly). Isso é essencial, porque as correções saem em dias quando o YouTube muda.

## Android

**Plano A — `youtubedl-android`** (Kotlin, usada pelo Seal e pelo YTDLnis, GPL-3.0):
- Embute Python 3.12, o binário zipimport oficial do yt-dlp (já com EJS), ffmpeg 7.1.1 e aria2c; suporta páginas de 16 KB; minSdk 24; atualiza o yt-dlp em tempo de execução.
- Runtime JS: Deno não existe para Android (seriam ~95 MB) e Node (~71 MB) foi rejeitado pelo tamanho. A **0.18.1 (16/11/2025) incluiu QuickJS (~900 KB)**, e o mantenedor confirmou a saída `[jsc:quickjs] Solving JS challenges`.
- ⚠️ **Riscos:** nenhum commit desde 16/11/2025; issue aberta [#371](https://github.com/yausername/youtubedl-android/issues/371), "libqjs.so takes too long to load" (out/2026); usuários do Seal ainda relatam o aviso de runtime ausente (o app precisa passar `--js-runtimes`).

**Plano B — Chaquopy + yt-dlp + V8 do sistema:** Python 3.13 embutido via Chaquopy (MIT; já existe o artefato `yt-dlp-android` nesse modelo) e um *JSC provider* (a API base de plugins de desafio JS do yt-dlp é pública) que execute o desafio no **V8 do Android via `androidx.javascriptengine` (JavaScriptSandbox)**. É mais rápido que o QuickJS e dispensa binário extra, mas dá mais trabalho; só se o plano A falhar no spike.

**Plano C — complementar:** quando o celular estiver na mesma rede do PC, delegar o download ao PC (ver [06](06-sync.md)).

Descartados:
- `youtube_explode_dart`: Dart puro, mas historicamente quebra mais e demora mais para ser corrigido que o yt-dlp.
- NewPipeExtractor: em Java; a pesquisa não achou sinal claro de correção recente, e teríamos dois extratores diferentes para manter.

## "Melhor qualidade possível" na prática

- Para contas comuns, o YouTube entrega no máximo **Opus ~130–160 kbps VBR (formato 251, WebM)** ou **AAC 128 kbps (140, M4A)**. O YouTube Music Premium tem formatos de até ~256 kbps, mas exige cookies da conta → risco de bloqueio da conta Google; **não recomendado**.
- Converter para MP3 320 kbps **não melhora nada**: recodifica um áudio já comprimido, perde um pouco e ocupa mais espaço (é o que sites como o yt-to-mp3 fazem).
- Estratégia: baixar o melhor áudio original (preferindo Opus) e **remuxar sem recodificar** para `.opus` (Ogg). Fica com a mesma qualidade da fonte, arquivo menor e tags padrão. Opção extra "compatibilidade" (MP3/M4A) para som de carro etc.
- Comando base (a validar no spike):
  `yt-dlp -f "bestaudio[acodec=opus]/bestaudio" -x --audio-format opus --audio-quality 0 --embed-metadata --embed-thumbnail --download-archive arquivo.txt --sponsorblock-remove music_offtopic`
  - Se a fonte já é Opus, o yt-dlp copia o fluxo sem recodificar.
  - `--download-archive` evita baixar duas vezes o mesmo vídeo.
  - `--sponsorblock-remove music_offtopic` corta trechos não musicais de clipes (API comunitária gratuita).
  - Em playlists grandes, usar `--sleep-requests`/`--sleep-interval` para evitar bloqueio temporário (HTTP 429).
  - Embutir a capa em `.opus` usa a biblioteca mutagen: confirmar se o Python da `youtubedl-android` a inclui; se não incluir, gravar tags e capa pelo app.

## Metadados vindos do YouTube Music

Faixas "Topic" (Art Tracks) do YT Music já trazem `track`, `artist`/`artists`, `album` e `release_year`/`release_date` no JSON do yt-dlp → usar direto. A capa vem da thumbnail (recortar para quadrado). Clipes e uploads comuns passam pelo pipeline de [04](04-reconhecimento.md).

## Integração no app

- Android: aparecer no menu **Compartilhar** do YouTube/YT Music; colar link; fila com retomada; notificação de progresso. Serviço em primeiro plano do tipo `dataSync` (no Android 15 limitado a 6 h a cada 24 h; para filas enormes, *user-initiated data transfer job*).
- Destino no Android: baixar no cache do app e mover via **MediaStore** para `Music/SoundMix/<Artista>/<Álbum>/`. Fica visível para outros players e não precisa de permissão especial de armazenamento.
- Windows: colar ou arrastar o link; pasta configurável.

## Riscos e mitigação

| Risco | Mitigação |
|---|---|
| YouTube muda e quebra downloads | Atualização do yt-dlp dentro do app; canal nightly opcional |
| Mais clientes passam a exigir PO Token | No Windows, plugin `bgutil-ytdlp-pot-provider`; no Android, acompanhar a comunidade |
| Bloqueio temporário por excesso de requisições | Pausas entre requisições, pouca concorrência, sem cookies |
| `youtubedl-android` abandonada | É open source: manter um fork; ou plano B (Chaquopy) |

## Spikes da Fase 0

- **S1 (Windows):** yt-dlp + Deno; 1 faixa + 1 playlist do YT Music; conferir o formato escolhido, o tempo, os metadados e as tags.
- **S2 (Android, no seu celular):** `youtubedl-android` 0.18.1 + QuickJS; tempo por faixa (atenção à #371), taxa de sucesso em 20 faixas, tamanho final do APK.

## Fontes

- [yt-dlp wiki — EJS](https://github.com/yt-dlp/yt-dlp/wiki/EJS) · [anúncio dos novos requisitos (#14404)](https://github.com/yt-dlp/yt-dlp/issues/14404) · [aviso de runtime ausente (#15012)](https://github.com/yt-dlp/yt-dlp/issues/15012) · [cliente android_vr instável (#16150)](https://github.com/yt-dlp/yt-dlp/issues/16150)
- [youtubedl-android](https://github.com/yausername/youtubedl-android) · [#337 "JS Runtime needed" (resolvido com QuickJS)](https://github.com/yausername/youtubedl-android/issues/337)
- [Seal #2543 — aviso de runtime no Android 16](https://github.com/JunkFood02/Seal/issues/2543)
- [Estrangulamento sem resolver o desafio "n"](https://dev.to/nareshipme/fixing-yt-dlp-in-docker-n-challenge-ejs-scripts-deno-2x-and-the-playerclientios-cookie-trap-54d6) · [ytdlp-jsc (solver sem runtime externo)](https://dev.to/ahaoboy/ytdlp-jsc-a-js-challenge-solver-without-runtime-dependencies-3ag3)
- [androidx.javascriptengine](https://developer.android.com/develop/ui/views/layout/webapps/jsengine) · [yt-dlp-android via Chaquopy](https://central.sonatype.com/artifact/dev.ffmpegkit-maintained/yt-dlp-android)

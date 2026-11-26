# Spike S1 — Downloader no Windows (yt-dlp + Deno)

**Data:** 26/11/2026 · **Status:** ✅ validado

## Ambiente

| Item | Versão |
|---|---|
| yt-dlp | 2026.11.23 (`yt-dlp.exe` oficial; Python 3.14.10 embutido; inclui `yt_dlp_ejs` 0.8.0, mutagen 1.48.1, curl_cffi 0.17.0) |
| Deno | 2.9.8 (na mesma pasta do `yt-dlp.exe`, detectado automaticamente) |
| FFmpeg | 9.0.1 (gyan.dev, já instalado via winget) |
| QuickJS-NG | 0.18.0 (só para comparação) |
| Pasta | `%USERPROFILE%\develop\tools\yt-dlp\` |

Faixas de teste: Alan Walker (NCS / "Topic" do YT Music) — *Fade* e as 3 primeiras faixas do álbum *Walkerworld*.

## Resultados

### 1. Runtime JS e formatos
- O yt-dlp achou o Deno sozinho: `[jsc:deno] Solving JS challenges using deno`.
- Formatos só de áudio de uma faixa do YT Music:

| ID | Codec | Bitrate | Taxa | Observação |
|---|---|---|---|---|
| **251** | Opus (WebM) | ~141 kbps | 48 kHz | **melhor qualidade disponível** |
| 140 | AAC-LC (M4A) | ~130 kbps | 44,1 kHz | alternativa compatível |
| 250 / 249 | Opus | 71 / 54 kbps | 48 kHz | baixa |
| 139 | HE-AAC | 49 kbps | 22 kHz | baixa |
| 233 / 234 | HLS | — | — | streaming |

### 2. Metadados do YT Music (JSON do yt-dlp)
`track`, `artist`, `artists`, `album`, `release_year` (2022), `release_date` (20220603), `duration` e 45 thumbnails, incluindo uma **quadrada de 544×544** (arte do álbum). A descrição "Provided to YouTube by…" traz gravadora, ℗, data de lançamento, compositores, letristas e produtores.

### 3. Download de uma faixa
- **11 s no total** (inclui 3 s de pausa exigida pelo site); download a ~10 MiB/s.
- Resultado: `.opus` de 4,5 MB, Opus 48 kHz estéreo 141 kbps — **cópia do fluxo original, sem recodificar**.
- O `--download-archive` pulou corretamente o mesmo vídeo na segunda tentativa.

### 4. Tags: padrão × corrigido

| Campo | `--embed-metadata` padrão | Com `yt-dlp-soundmix.conf` |
|---|---|---|
| Data | ❌ data do upload (2026) | ✅ ano de lançamento (2023) |
| Nº da faixa | ❌ ausente | ✅ 1, 2, 3… |
| Artista do álbum | ❌ ausente | ✅ 1º artista ("Alan Walker") |
| Comentário/descrição | ❌ descrição inteira | ✅ removido |
| Gênero | ❌ "Music" | ✅ removido |
| Capa | ❌ 1280×720 com faixas cinzas | ✅ 720×720 (recorte central) |
| Pasta | ❌ álbum separado por participação | ✅ `Alan Walker/Walkerworld/02 Heart over Mind.opus` |

### 5. Álbum / playlist
URL de álbum do YT Music (`music.youtube.com/browse/MPREb_…`) é redirecionada para a playlist `OLAK5uy_…`. **3 faixas em 38 s (~12,7 s por faixa)**, já com pausas educadas.

### 6. Com e sem runtime JS (extração completa, sem cache, 3 faixas)

| Runtime | Tempo por faixa | Observação |
|---|---|---|
| Deno 2.9.8 | **5,3–5,9 s** | padrão recomendado |
| QuickJS-NG 0.18.0 | **10,5–11,7 s** | ~6 s a mais por faixa, num Ryzen 7 5800H |
| Nenhum | 3,4–4,0 s | aviso de "obsoleto"; hoje o formato 251 ainda baixou a 15 MiB/s |

### 7. Correções posteriores (26/11/2026, depois do S2)
- A configuração precisa começar com `# coding: utf-8`: sem isso, o yt-dlp no Windows lê o arquivo em cp1252 e falha nos comentários com acentos.
- Nº da faixa: `%(playlist_index|)s` deixa o campo vazio em faixas avulsas (antes gravava `NA`).

## Conclusões (vão para o ADR do downloader)

1. **Windows: validado.** `yt-dlp.exe` + `deno.exe` lado a lado + FFmpeg funcionam de ponta a ponta.
2. **"Melhor qualidade" confirmada:** formato 251 (Opus ~141 kbps) copiado sem recodificar.
3. **Tags:** a configuração resolve, mas no app é melhor o yt-dlp só baixar/remuxar e **o SoundMix gravar as tags** a partir do JSON (mais controle: data completa, capa quadrada em alta resolução, créditos extraídos da descrição para o banco e para o Studio).
4. **Capa:** preferir a thumbnail quadrada do `googleusercontent` (dá para pedir maior); recorte central da 16:9 como reserva.
5. **Android:** o QuickJS custa ~6 s a mais por faixa já no PC; no celular deve ser 2–3× pior → o plano B (V8 do Android via `androidx.javascriptengine`) ganha força; medir no S2. Hoje o download sem runtime ainda funciona para áudio, mas isso pode mudar a qualquer momento.
6. **Ritmo seguro:** ~12 s por faixa em playlists (≈ 10 min para 50 faixas).

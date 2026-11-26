# ADR 0001 — Downloader no Windows: yt-dlp + Deno, com tags gravadas pelo app

- **Status:** aceito
- **Data:** 26/11/2026
- **Validação:** [spike S1](../../spikes/s1-ytdlp-windows/RESULTADOS.md)

## Contexto

O SoundMix precisa baixar faixas e playlists do YouTube/YT Music na melhor qualidade, sem sites de terceiros e sem custo. Desde o yt-dlp 2025.11.12, o YouTube exige um runtime JavaScript para resolver os desafios de assinatura e do parâmetro "n".

## Decisão

1. Usar o **`yt-dlp.exe` oficial** com o **`deno.exe` na mesma pasta** (detecção automática) e o FFmpeg, executados como processo filho pelo app.
2. Baixar o **melhor áudio original** (`bestaudio[acodec=opus]/bestaudio` → formato 251, Opus) e **remuxar para `.opus` sem recodificar**.
3. O yt-dlp só baixa e remuxa; **o SoundMix grava as tags, a capa e a organização de pastas** a partir do JSON do yt-dlp (`-J`/`--print`). A configuração `yt-dlp-soundmix.conf` fica como referência e como modo de linha de comando.
4. Capa: thumbnail quadrada do `googleusercontent` em alta resolução; recorte central da 16:9 como reserva.
5. Atualizar o yt-dlp pelo próprio app (`-U`, canal stable; nightly opcional).
6. Ritmo educado: `--sleep-requests 1`, poucos downloads simultâneos, sem cookies de conta.

## Consequências

- (+) Qualidade máxima real (Opus ~141 kbps) e arquivos menores que MP3 320.
- (+) Controle total dos metadados (data de lançamento, nº da faixa, artista do álbum, créditos da descrição para o banco e o Studio).
- (−) Precisamos distribuir e atualizar dois executáveis (~22 MB + ~94 MB) junto com o app no Windows.
- (−) O YouTube pode mudar a qualquer momento; a atualização do yt-dlp dentro do app é obrigatória.
- O Android segue em aberto (ver spike S2): o QuickJS custa ~6 s a mais por faixa já no PC.

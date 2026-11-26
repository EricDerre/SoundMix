# Roadmap do SoundMix

Cada fase só começa depois dos spikes que a destravam. Toda decisão importante vira um ADR em `docs/adr/`.

## Fase 0 — Ambiente e validação ← próxima

- [x] **S0** Instalar Flutter, Android Studio, SDK, NDK e emulador; `flutter doctor -v`; "olá mundo" rodando no Windows (VS 2026), no emulador e no celular real (POCO X5 5G). ✅ 26/11/2026 — [resultados](../spikes/s0_hello/RESULTADOS.md).
- [x] **S1** Downloader no Windows (yt-dlp + Deno): uma faixa e uma playlist do YT Music. ✅ 26/11/2026 — [resultados](../spikes/s1-ytdlp-windows/RESULTADOS.md), [ADR 0001](adr/0001-downloader-windows.md)
- [x] **S2** Downloader no Android (`youtubedl-android` 0.18.1 + QuickJS) no seu celular. ✅ 26/11/2026 — 20/20 faixas, ~18–21 s por faixa — [resultados](../spikes/s2_ytdlp_android/RESULTADOS.md), [ADR 0004](adr/0004-downloader-android.md)
- [x] **S3** Motor do player: `mpv_audio_kit` × `media_kit` no Android e no Windows. ✅ 26/11/2026 — [resultados](../spikes/s3_harness/RESULTADOS.md), [ADR 0002](adr/0002-motor-de-audio.md): vence o `mpv_audio_kit`; no celular, segundo plano com tela apagada e soneca forçada sem falhas. ⏳ Bateria em 1 h.
- [x] **S4** Assinatura do Shazam em Dart. ✅ 26/11/2026 com 19 trechos degradados artificialmente — [resultados](../spikes/s4_shazam/RESULTADOS.md), [ADR 0003](adr/0003-reconhecimento.md). ⏳ Falta gravação real de microfone.
- [ ] **S7** Tela de bloqueio própria no seu celular: abrir o player por cima do bloqueio quando a tela apaga com música tocando — testar a permissão "Aparecer sobre outros apps" (com "Permitir configurações restritas") e a notificação de tela cheia.
- [ ] ADRs: motor de áudio, estratégia do downloader no Android, reconhecimento.

## Fase 1 — Fundação + player offline (estilo Musicolet)

Estrutura do projeto, banco (`drift`), leitura da biblioteca (MediaStore no Android, pastas no Windows), filas, reprodução em segundo plano, notificação e controles padrão na tela de bloqueio, SMTC no Windows, temas e layouts, mini-player, letras (LRC + LRCLIB), timer, EQ com presets, ReplayGain, visualizador dentro do app.

## Fase 1b — Visualizador fora do app

Notificação/barra de status: player de mídia do sistema caprichado (capa, cores, botões extras, barra ondulada nativa) — o Android 13+ não permite animar um visualizador ali. Visualizador animado na **tela de bloqueio própria** do SoundMix (decidido; depende do spike S7).

## Fase 2 — Downloader + gestão da biblioteca

Compartilhar → SoundMix, colar link, playlists, fila com retomada, pipeline de metadados (YT Music → MusicBrainz → AcoustID), capas, organização em pastas, duplicados, atualização do yt-dlp dentro do app.

## Fase 3 — Reconhecimento

Microfone e áudio interno, histórico, fila offline, botão "baixar esta música".

## Fase 4 — Studio

Antes: **S5** (stems no PC e no celular; mixer + Signalsmith). Análise (BPM, batidas, tom, afinação), pitch e tempo, loop A-B, metrônomo, afinador, stems (PC primeiro), MIDI.

## Fase 5 — PC ↔ celular

Antes: **S6** (descoberta na sua rede). Pareamento, sincronização de dados, transferência de músicas, controle remoto, delegar tarefas ao PC.

## Fase 6 — Lançamento

Instaladores, atualização automática pelo GitHub, documentação de uso.

# Roadmap do SoundMix

Cada fase só começa depois dos spikes que a destravam. Toda decisão importante vira um ADR em `docs/adr/`.

## Fase 0 — Ambiente e validação ← próxima

- [x] **S0** Instalar Flutter, Android Studio, SDK, NDK e emulador; `flutter doctor -v`; "olá mundo" rodando no Windows (VS 2026), no emulador e no celular real (POCO X5 5G). ✅ 26/11/2026 — [resultados](../spikes/s0_hello/RESULTADOS.md).
- [x] **S1** Downloader no Windows (yt-dlp + Deno): uma faixa e uma playlist do YT Music. ✅ 26/11/2026 — [resultados](../spikes/s1-ytdlp-windows/RESULTADOS.md), [ADR 0001](adr/0001-downloader-windows.md)
- [x] **S2** Downloader no Android (`youtubedl-android` 0.18.1 + QuickJS) no seu celular. ✅ 26/11/2026 — 20/20 faixas, ~18–21 s por faixa — [resultados](../spikes/s2_ytdlp_android/RESULTADOS.md), [ADR 0004](adr/0004-downloader-android.md)
- [x] **S3** Motor do player: `mpv_audio_kit` × `media_kit` no Android e no Windows. ✅ 26/11/2026 — [resultados](../spikes/s3_harness/RESULTADOS.md), [ADR 0002](adr/0002-motor-de-audio.md): vence o `mpv_audio_kit`; no celular, segundo plano com tela apagada e soneca forçada sem falhas. ✅ 27/11/2026, CPU contra o Musicolet com a tela apagada: com o AAudio em economia de energia, o áudio do sistema gasta o mesmo; o processo do app gasta ~3,4× (12,7% contra ~3,7% de um núcleo), ~2/3 no mpv e ~1/3 no Flutter/Dart → otimizar na Fase 1.
- [x] **S4** Assinatura do Shazam em Dart. ✅ 26/11/2026 com 19 trechos degradados artificialmente — [resultados](../spikes/s4_shazam/RESULTADOS.md), [ADR 0003](adr/0003-reconhecimento.md). ✅ 27/11/2026 com microfone real: celular 13/13, PC 6 de 7 — [resultados](../spikes/s4_mic/RESULTADOS.md).
- [x] **S7** Tela de bloqueio própria: abrir o player por cima do bloqueio quando a tela apaga com música tocando. ✅ 27/11/2026 — [resultados](../spikes/s7_lockscreen/RESULTADOS.md), [ADR 0005](adr/0005-tela-de-bloqueio.md): funciona no emulador Android 16 e no celular, até em Flutter a 60 quadros/s, mas no Xiaomi exige 2 ou 3 permissões. **Decisão:** visualizador só no app; no bloqueio, os controles de mídia do sistema.
- [x] ADRs: [0002 motor de áudio](adr/0002-motor-de-audio.md), [0004 downloader no Android](adr/0004-downloader-android.md), [0003 reconhecimento](adr/0003-reconhecimento.md), [0005 tela de bloqueio](adr/0005-tela-de-bloqueio.md).

## Fase 1 — Fundação + player offline (estilo Musicolet)

Estrutura do projeto, banco (`drift`), leitura da biblioteca (MediaStore no Android, pastas no Windows), filas, reprodução em segundo plano (AAudio em economia de energia, sem atualizações de posição com a tela apagada, buffer de áudio maior, app quieto quando pausado; medir por thread contra o Musicolet), notificação e controles padrão na tela de bloqueio, SMTC no Windows, temas e layouts, mini-player, letras (LRC + LRCLIB), timer, EQ com presets, ReplayGain, visualizador dentro do app.

## Fase 1b — Notificação e tela de bloqueio

O player de mídia do sistema, o mais completo possível: capa, cores, botões extras (favoritar, repetir, aleatório, ±10 s) e a barra de progresso ondulada nativa. É o mesmo na notificação, nas configurações rápidas e na tela de bloqueio, sem permissões extras. O visualizador animado fica **só dentro do app** (decidido em 27/11/2026). A tela de bloqueio própria foi validada no S7 e fica como opção futura ([ADR 0005](adr/0005-tela-de-bloqueio.md)).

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

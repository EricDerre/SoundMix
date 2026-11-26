# 03 — Player, motor de áudio e visualizador

## O que o player precisa ter (base: Musicolet)

- Offline, sem anúncios, sem conta, sem depender de internet.
- Biblioteca por pastas, álbuns, artistas e gêneros; busca; editor de tags.
- Várias filas, retomar de onde parou, timer de desligamento, controles de fone (1/2/3 toques), widget.
- Letras embutidas e sincronizadas (LRC), modo karaokê.
- Som: equalizador (gráfico e paramétrico) com presets, pré-amplificação, limitador, normalização (ReplayGain / loudness), crossfade, balanço, mono, velocidade.
- Aparência: temas (claro, escuro, AMOLED, cor da capa), vários layouts da tela do player, mini-player, ordem das abas.
- Windows: as mesmas funções com layout de desktop, controles de mídia do Windows (SMTC) e botões na miniatura da barra de tarefas.

## Motores avaliados (pub.dev, 26/11/2026)

| Pacote | Versão / data | Android · Windows | Prós | Contras |
|---|---|---|---|---|
| `mpv_audio_kit` | 0.8.0 · 24/11/2026 | Android 7+ · Windows 10+ | libmpv só de áudio; 86 efeitos FFmpeg tipados (EQ, loudnorm, limiter…); **FFT ao vivo**, PCM, forma de onda, varredura de loudness; gapless; ReplayGain; **controles de mídia em todas as plataformas** (serviço em primeiro plano no Android, controles do sistema no Windows) | Pré-1.0, um único mantenedor, pouca adoção (57 likes, ~4,7 mil downloads), versões muito seguidas; baixa a libmpv durante o build |
| `media_kit` | 1.2.6 · ~dez/2025 | Android 5+ · Windows 7+ | Muito usado (919 likes), MIT, libmpv | **Sem release há ~11 meses**; sem FFT; sem controles de mídia próprios |
| `just_audio` + `audio_service` | 0.10.6 / 0.18.19 · ~jul/2026 | Sim · só com pacote extra | Maduros; ExoPlayer no Android (ótimo para bateria) | EQ e pitch só no Android; no Windows depende do `media_kit`; FFT experimental; `audio_service` não suporta Windows (existem `audio_service_win` 0.0.3 e `smtc_windows` 1.1.0) |
| `flutter_soloud` | 5.3.2 · 23/11/2026 | Android 5+ · Windows | MIT, muito ativo; várias vozes sincronizadas com precisão de amostra; barramentos; EQ paramétrico; FFT; MP3/WAV/FLAC/Ogg (Vorbis e Opus) + AAC/M4A pelos decodificadores nativos | Motor de baixo nível: sem fila e sem controles de mídia; pitch shift simples; sem time-stretch; até 8 filtros por escopo |

## Validação prática (spike S3, Windows, 26/11/2026)

Detalhes em [`spikes/s3_harness/RESULTADOS.md`](../../spikes/s3_harness/RESULTADOS.md) e [ADR 0002](../adr/0002-motor-de-audio.md).
- ✅ Os dois motores tocam Opus/WebM/M4A/FLAC/MP3 e fazem gapless exato em Opus, FLAC e MP3 (M4A gerado pelo FFmpeg falha nos dois).
- ✅ `mpv_audio_kit`: EQ ao vivo sem estalos, FFT de 64 bandas a até 60 quadros/s com a placa real, SMTC funcionando, ~12% de 1 núcleo e ~84 MB.
- ❌ `media_kit`: EQ via `af` estala a cada troca (só fica limpo com `af-command` feito à mão); sem FFT e sem SMTC.
- ⏳ Falta o Android (segundo plano, tela de bloqueio, bateria) no celular real.

## Recomendação

- **Player:** `mpv_audio_kit` como candidato principal, porque cobre quase tudo numa API só (formatos, gapless, EQ, FFT, controles de mídia). Isso fica **condicionado ao spike S3**. Plano B: `media_kit` + `audio_service` (+ `audio_service_win`/`smtc_windows`), com a FFT calculada à parte.
- O motor fica atrás de uma interface `AudioEngine`, para poder trocar sem reescrever o app.
- **Studio:** motor separado (`flutter_soloud` + Signalsmith Stretch), ver [05](05-studio.md).

## Visualizador

**Dentro do app:** barras, ondas ou círculo desenhados com `CustomPainter`/shaders a partir da FFT do motor. Não precisa de permissão de microfone.

**Notificação / barra de status (Android):** a notificação de mídia é desenhada pelo próprio sistema. **Não dá para animar um visualizador nela**, e o sistema limita as atualizações de notificação a poucas por segundo. Dá para personalizar capa, cores, botões e barra de progresso.

**Tela de bloqueio — três caminhos (podem coexistir):**

| Opção | Como fica | Prós | Contras |
|---|---|---|---|
| A. Tela de bloqueio própria (Activity com `showWhenLocked`) | Ao bloquear com música tocando, aparece o player do SoundMix por cima do bloqueio, com visualizador animado (estilo Poweramp) | Controle total do visual | É uma tela "a mais", que o usuário desliza para sair |
| B. Papel de parede animado (live wallpaper) | Visualizador desenhado no fundo da tela inicial e do bloqueio | Discreto e bonito | Depende do fabricante permitir live wallpaper no bloqueio |
| C. Sobreposição na borda / barra de navegação (estilo Muviz) | Faixa animada por cima de qualquer app | Aparece em qualquer app | Precisa da permissão "sobrepor a outros apps"; não aparece no bloqueio |

A API `Visualizer` do Android exigiria permissão de gravar áudio; usando a FFT do nosso motor, isso não é necessário.

**Windows:** mini-player "sempre no topo" com visualizador, controles na miniatura da barra de tarefas e no painel de mídia do Windows (SMTC).

## Spike S3 (Fase 0)

Comparar `mpv_audio_kit` e `media_kit` no Android e no Windows:
1. 30+ minutos tocando com a tela apagada, sem o sistema matar o app.
2. Gapless entre faixas de um álbum ao vivo.
3. Opus, M4A, FLAC e MP3.
4. FFT a 60 fps alimentando um visualizador.
5. Mudança de EQ ao vivo sem estalos.
6. Consumo de bateria em 1 h, comparado ao Musicolet.

## Fontes

- [mpv_audio_kit](https://pub.dev/packages/mpv_audio_kit) · [media_kit](https://pub.dev/packages/media_kit) · [just_audio](https://pub.dev/packages/just_audio) · [audio_service](https://pub.dev/packages/audio_service) · [flutter_soloud](https://pub.dev/packages/flutter_soloud)
- [audio_service_win](https://pub.dev/packages/audio_service_win) · [smtc_windows](https://pub.dev/packages/smtc_windows)

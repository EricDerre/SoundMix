# Spike S3 — Motor do player: `mpv_audio_kit` × `media_kit`

**Data:** 26/11/2026 · **Status:** ✅ Windows concluído · ⏳ Android (celular real) pendente

## Como foi testado

- `spikes/s3_harness/` — pacote Dart com os **mesmos testes automáticos** para os dois motores e um analisador de áudio validado por testes unitários: detecta pausa, corte ou salto num seno de 440 Hz (o arquivo de controle com pausa de 10 ms é medido como 10,0 ms).
- `spikes/s3_mpv_audio_kit/` e `spikes/s3_media_kit/` — apps Flutter que rodam a bateria com `--mode=…` e gravam um JSON. O do `mpv_audio_kit` também abre uma tela com visualizador e EQ para ouvir (sem argumentos).
- Mídia de teste em `%USERPROFILE%\develop\tmp\s3-media` (fora do git): a faixa *Fade* em Opus/WebM/M4A/FLAC/MP3, duas faixas de álbum e tons de 440 Hz cortados em duas partes.
- Para não fazer barulho: saída "nula" (toca sem som) ou "pcm" (grava a saída num WAV para análise); no teste da FFT com a placa real, volume 0 e sessão de áudio muda.

## Resultados (Windows 11, Ryzen 7 5800H)

| Critério | `mpv_audio_kit` 0.8.0 | `media_kit` 1.2.6 |
|---|---|---|
| Build Windows | ✅ 66 s; libmpv de 7,7 MB | ✅ 44 s; libmpv de 14,8 MB; aviso de CMake (pacote antigo) |
| Formatos (Opus, WebM, M4A, FLAC, MP3) | ✅ 5/5, início em 2–104 ms | ✅ 5/5, início em 15–65 ms |
| Gapless WAV / FLAC / Opus / MP3 | ✅ emenda exata (0 amostras perdidas) | ✅ igual |
| Gapless M4A (AAC gerado pelo FFmpeg) | ⚠️ perde 42,7 ms e salta na emenda | ⚠️ pausa de 8 ms |
| EQ ao vivo (trocas de ±6 dB a cada 10 ms) | ✅ 59 trocas, **nenhum estalo** (API pronta) | ❌ via propriedade `af`: 96 estalos em 90 trocas · ✅ com `af-command` feito à mão: 21 trocas, sem estalos |
| FFT para visualizador | ✅ 64 bandas (0–1); **60 quadros/s** com a placa real pedindo 16 ms (29/s no padrão); só ~20/s com a saída nula | ❌ não tem |
| Controles de mídia do Windows (SMTC) | ✅ título, artista, álbum e estado aparecem | ❌ não tem (exigiria `smtc_windows`/`audio_service_win`) |
| CPU, 20 s tocando | 12,3% de 1 núcleo (com FFT a 30/s) | 10,9% de 1 núcleo (sem FFT) |
| Memória (pico) | ~84 MB | ~87 MB |
| Manutenção | versão de 2 dias atrás; 1 mantenedor; pré-1.0 | ~11 meses sem release |

Observações:
- O espectro do `mpv_audio_kit` é calculado **depois do volume** (com volume 0 as barras zeram). Para um visualizador que não dependa do volume, testar o `stream.tap(..., side: TapSide.pre)`.
- A saída "pcm" do mpv roda centenas de vezes mais rápido que o tempo real; por isso o teste de EQ usa um tom de 5 minutos.
- O Flutter 3.50 marcou `package:flutter/material.dart` como obsoleto em favor do pacote `material_ui` — usar o novo na Fase 1.

## Conclusão (parte Windows)

O **`mpv_audio_kit`** vence em tudo o que importa para o SoundMix: EQ ao vivo sem estalos, espectro a 60 quadros/s, controles de mídia do Windows e manutenção ativa, com consumo igual. O **`media_kit`** continua viável como plano B, mas exigiria implementar à mão o EQ por comando, a FFT e o SMTC. Os dois tocam tudo e fazem gapless exato nos formatos que usaremos (Opus do YouTube, FLAC, MP3).

## Android (já verificado no PC)

- ✅ O app `mpv_audio_kit` compila em release para Android (108 s). APK por arquitetura, já com a libmpv: **arm64-v8a 24,0 MB**, armeabi-v7a 21,8 MB, x86_64 25,6 MB.

## Falta (no celular)

Segundo plano com a tela apagada por 30+ min, controles na notificação e na tela de bloqueio, saída AAudio, FFT no Android e consumo de bateria em 1 h.

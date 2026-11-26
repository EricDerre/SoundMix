# ADR 0002 — Motor de áudio do player: `mpv_audio_kit`

- **Status:** aceito — validado no Windows e no Android (POCO X5 5G, HyperOS 1.0/Android 14) em 26/11/2026; falta medir a bateria em 1 h
- **Data:** 26/11/2026
- **Validação:** [spike S3](../../spikes/s3_harness/RESULTADOS.md)

## Contexto

O player precisa tocar Opus/AAC/FLAC/MP3 com gapless, EQ ajustável ao vivo, espectro para o visualizador e integração com os controles de mídia do sistema, no Android e no Windows, com uma única API em Flutter. Os candidatos eram `mpv_audio_kit` (novo, muito ativo, 1 mantenedor) e `media_kit` (popular, sem release há ~11 meses), ambos baseados na libmpv.

## Decisão

1. Usar o **`mpv_audio_kit`** como motor do player.
2. Tudo atrás de uma interface própria (`AudioEngine`), para trocar de motor sem mexer nas telas.
3. Plano B documentado: `media_kit` + EQ por `af-command` + FFT própria + `smtc_windows`/`audio_service`.
4. Formato preferido da biblioteca baixada: Opus (gapless exato); evitar AAC gerado pelo FFmpeg para faixas que precisem de gapless.

## Consequências

- (+) EQ ao vivo sem estalos, espectro de até 60 quadros/s e SMTC prontos; libmpv menor (7,7 MB).
- (+) Mesmo núcleo mpv do `media_kit`: os formatos e o gapless são equivalentes, e a troca é barata se preciso.
- (−) Pacote pré-1.0 de um único mantenedor: fixar a versão, ler o changelog a cada atualização e manter o plano B vivo.
- (−) Licença da libmpv embutida: LGPL (o usuário precisa poder trocar a biblioteca); a build com Rubber Band é GPL.
- Android confirmado: 10 min de reprodução com tela apagada e soneca profunda forçada sem nenhuma interrupção; notificação de mídia ok; EQ ao vivo ok; FFT a ~59 quadros/s com AAudio em baixa latência (12–16 no modo padrão → ligar baixa latência só com o visualizador visível).
- Pendente: bateria real em 1 h comparada ao Musicolet.

# ADR 0002 — Motor de áudio do player: `mpv_audio_kit`

- **Status:** aceito — validado no Windows e no Android (POCO X5 5G, HyperOS 1.0/Android 14) em 26/11/2026; CPU com a tela apagada comparada ao Musicolet em 27/11/2026
- **Data:** 26/11/2026
- **Validação:** [spike S3](../../spikes/s3_harness/RESULTADOS.md)

## Contexto

O player precisa tocar Opus/AAC/FLAC/MP3 com gapless, EQ ajustável ao vivo, espectro para o visualizador e integração com os controles de mídia do sistema, no Android e no Windows, com uma única API em Flutter. Os candidatos eram `mpv_audio_kit` (novo, muito ativo, 1 mantenedor) e `media_kit` (popular, sem release há ~11 meses), ambos baseados na libmpv.

## Decisão

1. Usar o **`mpv_audio_kit`** como motor do player.
2. Tudo atrás de uma interface própria (`AudioEngine`), para trocar de motor sem mexer nas telas.
3. Plano B documentado: `media_kit` + EQ por `af-command` + FFT própria + `smtc_windows`/`audio_service`.
4. Formato preferido da biblioteca baixada: Opus (gapless exato); evitar AAC gerado pelo FFmpeg para faixas que precisem de gapless.
5. No Android, tocar com o AAudio em **economia de energia** (`aaudio-performance-mode=power-saving`, o caminho "deep buffer" do sistema). A baixa latência fica só para o visualizador na tela e para o Studio.

## Consequências

- (+) EQ ao vivo sem estalos, espectro de até 60 quadros/s e SMTC prontos; libmpv menor (7,7 MB).
- (+) Mesmo núcleo mpv do `media_kit`: os formatos e o gapless são equivalentes, e a troca é barata se preciso.
- (−) Pacote pré-1.0 de um único mantenedor: fixar a versão, ler o changelog a cada atualização e manter o plano B vivo.
- (−) Licença da libmpv embutida: LGPL (o usuário precisa poder trocar a biblioteca); a build com Rubber Band é GPL.
- Android confirmado: 10 min de reprodução com tela apagada e soneca profunda forçada sem nenhuma interrupção; notificação de mídia ok; EQ ao vivo ok; FFT a ~59 quadros/s com AAudio em baixa latência (12–16 no modo padrão → ligar baixa latência só com o visualizador visível).
- Bateria contra o Musicolet (27/11/2026, tempo de CPU com a tela apagada):
  - Com a saída de economia de energia, o áudio do sistema (`audioserver`) gasta o mesmo que com o Musicolet: ~4% de um núcleo. A saída padrão triplica esse gasto (13%).
  - O processo do app gasta ~12,7% de um núcleo, contra ~3,7% do Musicolet, quase tudo nos núcleos pequenos a 576 MHz. A diferença de energia é pequena, mas dá para reduzir.
  - Por thread: ~8% no mpv (decodificação e entrega do áudio) e ~4% no Flutter/Dart, que acorda ~28 vezes por segundo, provavelmente com as atualizações de posição. Pausado, o app cai para 0,03%.
  - Na Fase 1: desligar as atualizações de posição com a tela apagada, usar um buffer de áudio maior e medir de novo.
- **Correção (08/12/2026, Fase 1 etapa 5).** Medido de novo, com o app de verdade e o mesmo álbum nos dois apps, pelo `tools/perf/threads.sh`. O Musicolet gasta mais que o SoundMix:
  - processo: 12,7% de um núcleo, contra 9,5% do SoundMix;
  - somando audioserver e HAL: 19,2% contra 17,9%;
  - pausado: 0,33% contra 0,02%.

  O "~3,7%" de 27/11 estava errado: o teste lia o processo errado do Musicolet, e a fila dele acabou antes. Ficam três conclusões:
  - buffer de áudio maior (1–2 s) não reduz as acordadas do mpv, que seguem o ritmo do AAudio: fica em 200 ms;
  - saída em 16 bits não reduz o audioserver: fica o padrão;
  - a posição repassada pelo `mpv_audio_kit` ainda custa ~3,7% com a tela apagada, e só uma mudança no pacote resolve isso.
- (−) O HyperOS encerra processos em segundo plano que gastam mais de 2% de CPU em 25 min com a tela apagada: pausado, o player precisa parar timers e consultas e ter o estado salvo.

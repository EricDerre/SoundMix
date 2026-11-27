# Spike S4 com microfone real — celular e PC

**Data:** 27/11/2026 · **Status:** ✅ celular 13/13 · ✅ PC 6 de 7 gravações (a que falhou foi cortada pelo processamento do microfone do Windows)

Continuação do [S4](../s4_shazam/RESULTADOS.md). A assinatura já tinha sido validada com áudio degradado artificialmente. Aqui ela foi testada com gravação de verdade: acústica da sala, microfone do celular e do notebook, controle automático de ganho.

## Como foi testado

- **App `s4_mic` (Android):**
  - O Kotlin grava pelo microfone (`AudioRecord`, 16 kHz mono, 12 s) e toca trechos (`MediaPlayer`).
  - O Dart gera a assinatura com o mesmo pacote do S4 (`s4_shazam`) e consulta o Shazam.
  - Sem parâmetros, abre uma tela com o botão "Ouvir 12 s".
- **`tool/run_phone_mic.sh` (o celular grava):** o PC toca um trecho de cada música pelas caixas (`ffplay`), com o celular a ~1 m. Casos em `tool/casos_celular.tsv`.
- **`tool/run_pc_mic.sh` (o PC grava):** o celular toca o trecho pelo alto-falante, e o PC grava pelo microfone embutido do notebook ("Grupo de microfones (Realtek(R) Audio)", via `ffmpeg`/DirectShow). O reconhecimento usa o mesmo código Dart. Casos em `tool/casos_pc.tsv`.

## Resultados — o celular grava (POCO X5 5G)

| Caso | Fonte | Volume no PC | Nível gravado | Resultado | Ponto da música |
|---|---|---|---|---|---|
| On & On | reconhecimento de voz | alto | −35,3 dBFS | ✅ | 62,5 s (tocou a partir de 60 s) |
| Heart over Mind | reconhecimento de voz | alto | −38,9 | ✅ | 62,1 s (60) |
| Invincible | reconhecimento de voz | alto | −39,9 | ✅ | 106,4 s (120)* |
| Spectre 2.0 | reconhecimento de voz | alto | −43,7 | ✅ | 82,1 s (80) |
| Welcome to Walkerworld | reconhecimento de voz | alto | −42,9 | ✅ | 42,1 s (40) |
| On & On | reconhecimento de voz | baixo (−12 dB) | −48,5 | ✅ | 381,2 s (100)* |
| Heart over Mind | reconhecimento de voz | baixo | −48,9 | ✅ | 102,0 s (100) |
| Invincible | reconhecimento de voz | baixo | −48,1 | ✅ | 152,1 s (160)* |
| Spectre 2.0 | reconhecimento de voz | baixo | −51,9 | ✅ | 122,1 s (120) |
| Welcome to Walkerworld | reconhecimento de voz | baixo | −48,9 | ✅ | 82,0 s (80) |
| Heart over Mind | microfone padrão | baixo | −49,1 | ✅ | 102,1 s (100) |
| Spectre 2.0 | microfone padrão | baixo | −51,3 | ✅ | 121,9 s (120) |
| Só a sala (nada tocando) | reconhecimento de voz | — | −54,7 | ✅ nada reconhecido | — |

\* O título veio certo, mas o ponto da música não bate com o trecho tocado. O catálogo casou com outra versão da faixa, por exemplo uma coletânea ou mix em que a música começa mais tarde.

- **13 de 13 corretos.** No volume baixo, a música ficou só ~3–7 dB acima do ruído da sala (−54,7 dBFS) e mesmo assim foi reconhecida.
- **Fonte de áudio:** "reconhecimento de voz" (`VOICE_RECOGNITION`) e "microfone padrão" (`MIC`) deram o mesmo resultado e o mesmo nível nos casos difíceis.
- **Desempenho no celular:**
  - assinatura de 12 s em **207–246 ms**, ~2,2× o tempo do PC;
  - resposta do Shazam em **0,3–0,6 s**, com um caso de 1,9 s;
  - nenhum bloqueio por excesso de consultas.

## Resultados — o PC grava (notebook, microfone embutido)

| Caso | Resultado | Ponto da música |
|---|---|---|
| Heart over Mind | ✅ | 63,8 s (60) |
| Spectre 2.0 | ✅ | 83,2 s (80) |
| On & On | ✅ | 63,0 s (60) |
| Invincible | ⚠️ não tocou no celular: o app de teste não pedia `READ_MEDIA_VIDEO`, e o `.webm` deu `EACCES`. Corrigido no manifesto | — |
| Invincible (repetido, em `.opus`) | ✅ | 122,9 s (120) |
| Welcome to Walkerworld | ❌ nada reconhecido | — |
| Welcome to Walkerworld (repetido) | ✅ | 42,9 s (40) |

- **6 de 7 gravações válidas reconhecidas.** Na que falhou, **72% das janelas de 100 ms** estavam no nível do silêncio (<−52 dBFS), embora o celular continuasse tocando.
  - Nas outras gravações do PC com som moderado, 26–68% das janelas caíram ao silêncio.
  - Na mais alta (On & On, −17 dBFS), nenhuma caiu.
  - As gravações do celular não têm esses cortes.
- **Leitura:** o processamento de voz do Windows/Realtek no microfone embutido (supressão de ruído) trata música em volume moderado como ruído e a corta.
- **Volume do celular:** o roteiro tentou pôr o volume de mídia em 11, mas no HyperOS o comando do shell não muda o alto-falante (descoberto no teste de bateria do S3). O celular tocou no volume em que já estava.

## Conclusões (vão para o ADR 0003)

1. **Android: aprovado com microfone real.** Gravar 12 s com `VOICE_RECOGNITION` (com `MIC` de reserva), a 16 kHz mono, e gerar a assinatura em Dart no próprio celular (~0,2 s).
2. **O ponto da música que o Shazam devolve se refere à versão que ele casou.** Antes de usar esse ponto, por exemplo para sincronizar a letra, conferir que a duração ou o ISRC batem com a faixa local.
3. **Windows:**
   - para música tocando no próprio PC, usar o **áudio interno** (captura do que sai no Windows), e não o microfone;
   - com o microfone, tentar o modo "raw" (sem processamento), quando o dispositivo tiver, e repetir a escuta se não reconhecer.
4. **Armadilha do Android:** o MediaStore classifica `.webm` como vídeo, então ler `.webm` exige `READ_MEDIA_VIDEO`. O downloader grava `.opus` e não sofre com isso.

As gravações (WAV) ficaram só no PC, em `develop/tmp/s4-mic`, para análise.

# Spike S3 — Motor do player: `mpv_audio_kit` × `media_kit`

**Data:** 26/11/2026 · **Status:** ✅ Windows · ✅ Android (POCO X5 5G) · ✅ CPU contra o Musicolet com a tela apagada (27/11/2026)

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

## Android — POCO X5 5G (HyperOS 1.0, Android 14, Snapdragon 695), 26/11/2026

APK release arm64 com a libmpv: **24,0 MB**. Os testes rodam pela `MainActivity` com o extra `s3args`; os arquivos de entrada ficam em `Música/SoundMixTest`.

| Critério | Resultado |
|---|---|
| Formatos (Opus, WebM, M4A, FLAC, MP3) | ✅ 5/5, início em 50–97 ms |
| Gapless WAV / FLAC / Opus / MP3 | ✅ emenda exata, idêntico ao Windows (M4A perde 42,7 ms, igual) |
| EQ ao vivo | ✅ 186 trocas de ±6 dB; só 2 microtransientes (resíduo 0,007, quase inaudível) — limitar a ~20 atualizações/s ao arrastar o controle |
| FFT (padrão, buffer 200 ms) | ⚠️ 12–16 quadros/s mesmo pedindo 16 ms |
| FFT com AAudio "low-latency" + buffer 50 ms | ✅ **58,8 quadros/s** (16 ms) / 28,6 (33 ms) |
| Notificação de mídia | ✅ cartão do HyperOS com capa, título, artista, anterior/pausar/próximo e progresso; sessão `PLAYING` |
| **Segundo plano**: 10 min com tela apagada, cabo "desconectado" e soneca profunda forçada | ✅ **599,9 s de áudio em 600 s**, nenhuma travada, processo vivo, Dart nunca congelou (maior intervalo 10,007 s) |
| CPU tocando | 12,2% de 1 núcleo com FFT (tela ligada); 14,0% em segundo plano |
| Memória | ~188 MB |

**Conclusões do Android:**
- O motor está aprovado no celular: formatos, gapless, EQ ao vivo, notificação e — o mais importante — **segundo plano estável no HyperOS** com as configurações padrão de bateria.
- Visualizador: usar AAudio em baixa latência só enquanto o visualizador estiver na tela (ou interpolar as barras a 60 fps a partir de ~16 quadros/s) para não gastar bateria à toa.
- Comparação com o Musicolet: ver o [teste de bateria](#teste-de-bateria-contra-o-musicolet--27112026), abaixo. Ainda falta medir o custo de CPU do modo de baixa latência.
- Lição do HyperOS: `adb install` exige "Instalar via USB" e um toque no celular; pastas criadas pelo `adb` em `Android/data` não são acessíveis ao app.

## Teste de bateria contra o Musicolet — 27/11/2026

> **Correção (08/12/2026):** a conta do Musicolet abaixo (~3,7% de um núcleo) estava errada: o teste lia o processo errado e a fila dele acabou antes. Medido de novo com o app de verdade e o mesmo álbum nos dois apps, o Musicolet gasta mais que o SoundMix: 12,7% contra 9,5% no processo e 19,2% contra 17,9% somando o áudio do sistema. Ver [ADR 0002](../../docs/adr/0002-motor-de-audio.md) e a etapa 5 do [roadmap](../../docs/roadmap.md).

**Como foi:** `scripts/battery.sh 25`, com o celular no cabo e a tela apagada, avisando o Android de que estava "na bateria" (`dumpsys battery unplug`).

- **Fases:** repouso (10 min), Musicolet, SoundMix com a saída padrão do AAudio (modo de desempenho "none") e SoundMix com o AAudio em economia de energia ("power-saving"). As três últimas duraram 25 min cada.
- **Lista:** as 7 faixas da pasta `bateria` (26 min).
- **Medidas:** tempo de CPU de cada processo (`/proc/<pid>/stat`) e do aparelho inteiro (`/proc/stat`). Depois, os registros do Android (`dumpsys audio`, `logcat`, `batterystats`) mostraram o que aconteceu em cada fase.

### O que saiu diferente do planejado

- **O volume não foi a 0.** No HyperOS, `cmd media_session volume --set` muda o volume do dispositivo "default", e não o do alto-falante.
  - O Musicolet começou tocando no volume 5.
  - Entre 09:51 e 09:52, o volume foi baixado pelas teclas do celular até 0, e o Musicolet pausou.
  - 28 s depois, o volume subiu para 1 e ele voltou a tocar.
  - As duas fases do SoundMix tocaram no volume 1.
- **O Musicolet parou antes do fim da fase.** Ele não enxerga o `.webm`, que o MediaStore classifica como vídeo, então a fila dele tinha 6 faixas (21 min 32 s). Sem "repetir tudo", tocou ~21 dos 25 min.
- **O processo do Musicolet não foi medido.** A reprodução roda em `in.krosbits.musicolet:musicolet`, e o roteiro procurava `in.krosbits.musicolet`. A estimativa da tabela vem de um registro do próprio HyperOS.
- **O Musicolet não usa o `media.swcodec`** (0 s na fase dele). Ao contrário do que o plano supunha, ele decodifica no próprio processo, como o mpv. Não está 100% descartado que use um codec do fabricante, porque o `media.hwcodec` não foi medido.
- **Faltou o HAL de áudio** (`android.hardware.audio.service`). Pelo `batterystats`, ele gastou 47 s na fase econômica, quase o mesmo que o `audioserver`.
- **O `batterystats` não estimou o consumo:** veio "Computed drain: 0" neste celular.
- **No cabo, o celular nunca dorme.** Só o repouso já gastou 53% de um núcleo. Então o teste mede tempo de CPU, e não a energia da bateria.

### Resultados (CPU em % de um núcleo, enquanto tocava)

| Fase | App | `audioserver` | Soma | Reprodução |
|---|---|---|---|---|
| Musicolet | ~3,5–3,9%* | 3,8% | ~7,5% | ~21 min, com 1 pausa de 28 s (volume em 0) |
| SoundMix, saída padrão | 13,2% | 13,1% | 26,3% | 26 min, nenhuma travada, 6 trocas de faixa |
| SoundMix, economia de energia | 12,7% | 4,1% | 16,8% | 26 min, nenhuma travada, 6 trocas de faixa |

\* O HyperOS encerrou o processo do Musicolet às 10:23, 8 min depois de ele parar, por gastar CPU demais com a tela apagada (`ScreenOffCPUCheckKill`). Pelo registro, o processo usou 33,2 s de CPU nos 25 min anteriores, e ~14 desses minutos foram tocando.

- **O aparelho inteiro não serve para comparar.**
  - Em % de um núcleo: repouso 53,1; Musicolet ~82,6 (descontando os minutos parado); SoundMix padrão 83,7; SoundMix econômico 76,7.
  - O fundo varia mais do que a diferença entre os apps. Por essa conta, o SoundMix econômico teria gastado menos que o Musicolet, o que contradiz a medida por processo.
- **Núcleos e frequência:** na fase econômica, ~95% do tempo de CPU do app e ~96% do `audioserver` rodaram nos núcleos pequenos a 576 MHz (o segundo degrau mais baixo), o modo mais barato em energia.
- **Caminho de áudio:** o Musicolet toca pelo caminho "deep buffer" do Android (a flag `DEEP_BUFFER` aparece nos registros de áudio). O modo de economia de energia do AAudio leva o mpv para o mesmo caminho, por isso o `audioserver` fica igual.

### Diagnóstico por thread (`scripts/threads.sh`, 27/11/2026)

O app do S3 tocou 3 min com a tela apagada e a saída em economia de energia, e depois ficou 1 min pausado. A CPU de cada thread vem de `/proc/<pid>/task/*/schedstat`.

| Thread | O que é | CPU (% de 1 núcleo) | Acordadas/s |
|---|---|---|---|
| `core` | núcleo do mpv: decodifica e alimenta a saída | 5,8% | 35 |
| principal (`3_mpv_audio_kit`) | thread principal do Android; o Flutter roda o Dart do app nela | 2,5% | 27 |
| `AudioTrack` | chamada do AAudio que busca o áudio no mpv | 2,5% | 19 |
| `DartWorker` | thread da máquina virtual do Dart | 1,6% | 28 |
| **app inteiro** | | **12,5%** | **109** |

- **Áudio do sistema no mesmo intervalo:** `audioserver` 3,8% e HAL de áudio 2,8%.
- **Pausado:** o app cai para 0,03% de um núcleo e 1,5 acordadas/s, bem abaixo do limite do HyperOS (2%).
- **mpv (`core` + `AudioTrack`): ~8,3%.** Sozinho, ele já gasta mais que o processo inteiro do Musicolet (~3,7%).
- **Flutter/Dart (principal + `DartWorker`): ~4,1%, com ~55 acordadas/s.**
  - As duas threads acordam ~28 vezes por segundo, provavelmente no ritmo das atualizações de posição que o app de teste assina.
  - Com a tela apagada, ninguém precisa delas: o Android faz a barra de progresso da notificação andar sozinha, a partir do estado da sessão de mídia.
- **O que tentar na Fase 1:**
  1. Desligar as atualizações de posição com a tela apagada, ou reduzi-las a 1 por segundo.
  2. Usar um buffer de áudio maior no mpv, para acordar menos vezes.
  3. Medir de novo, por thread e contra o Musicolet.

### Conclusões

1. **Tocar em segundo plano com o AAudio em economia de energia.** Esse modo corta o `audioserver` em 3,2× (197 → 61 s) e o deixa no nível do Musicolet. A baixa latência fica só para o visualizador na tela e para o Studio.
2. **O processo do SoundMix gasta ~3,4× o do Musicolet** (12,7% contra ~3,7% de um núcleo).
   - Em energia, a diferença é pequena, porque quase tudo roda nos núcleos pequenos em frequência baixa.
   - Ainda dá para melhorar. Pelo diagnóstico por thread, ~2/3 dessa CPU vão para o mpv e ~1/3 para o lado Flutter/Dart, que acorda ~28 vezes por segundo.
3. **Estabilidade:** com a tela apagada, o SoundMix tocou 2 × 26 min sem nenhuma travada.
4. **O HyperOS encerra processos em segundo plano que gastam mais de 2% de CPU em 25 min com a tela apagada.** Foi o que aconteceu com o Musicolet depois de parar. Pausado, o app de teste já fica quieto (0,03%); o player do SoundMix precisa continuar assim e ter o estado salvo.

### Para a próxima medição (corrigir o `battery.sh` antes)

- **Volume:** usar as teclas (`input keyevent KEYCODE_VOLUME_UP/DOWN`) e conferir o volume do alto-falante no `dumpsys audio`. Usar 1, e não 0, porque o Musicolet pausa no 0.
- **Processos:** medir por uid (todos os processos de cada app) e incluir o HAL de áudio, o `mediaserver` e o `media.hwcodec`.
- **Lista:** só `.opus` na pasta, "repetir tudo" no Musicolet, e conferir a cada minuto que ele continua tocando.
- **Saídas:** tirar a coluna de mAh do `batterystats`.
- **Energia de verdade:** rodar sem o cabo, com um roteiro no próprio celular lendo o contador de carga.

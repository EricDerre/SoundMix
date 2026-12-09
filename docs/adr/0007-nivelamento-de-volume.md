# ADR 0007 — Nivelamento de volume: como medir e aplicar o ganho

- **Status:** aceito
- **Data:** 08/12/2026
- **Validação:** testes de integração no Windows (`integration_test/app_test.dart`, Ryzen 7 5800H), comparados com o FFmpeg; no celular, o POCO X5 5G com a biblioteca real (ver Consequências).

## Contexto

Na biblioteca do celular há músicas mais altas e mais baixas, e o usuário pediu que o app nivele o volume entre elas sozinho (08/12/2026). As regras de som do projeto continuam valendo:
- cada arquivo toca no formato e na taxa dele, sem recodificar nem reamostrar;
- nada de compressão dinâmica por padrão, para não achatar a música;
- o ganho tem proteção de pico.

A biblioteca do celular tem 406 faixas, quase todas com perdas: 219 M4A, 160 MP3, 21 Ogg, 5 FLAC e 2 WAV. Os arquivos baixados do YouTube não trazem tags ReplayGain, e as tags que existem vêm de programas diferentes. Por isso o app mede todos os arquivos do mesmo jeito.

O plano era usar a medição de loudness que o `mpv_audio_kit` oferece (`stream.loudnessScan`). No celular, ela parou depois de poucas faixas, e a investigação mostrou que não serve (item 3).

## Decisão

1. **Medida: EBU R128.** Para cada arquivo, a loudness integrada (em LUFS) e o pico real (em dBTP).
   - Ficam no banco: `tracks.loudness`, `true_peak` e `loudness_state`.
   - O estado vale 0 (a medir), 1 (medida) ou 2 (não dá para medir).
2. **Como medir: um segundo player do `mpv_audio_kit`, mudo,** atrás da interface `LoudnessAnalyzer` (`MpvLoudnessAnalyzer`):
   - saída nula e sem relógio (`setAudioDriver('null')` e `setAudioNullUntimed(true)`): toca o arquivo o mais rápido que a CPU deixa, sem som;
   - o filtro `ebur128` do FFmpeg na cadeia desse player, com pico real e metadados;
   - no fim do arquivo, lê o resultado em `af-metadata/aek_ebur128_0`: um JSON com `lavfi.r128.I` e os picos, que vêm lineares;
   - uma medição de cada vez; desiste de um arquivo que não abre ou que passa de 3 min.
3. **A medição nativa do `mpv_audio_kit` (`stream.loudnessScan`) fica de fora.** Ela é uma só por processo, dividida entre todos os players:
   - se o player principal carrega um arquivo no meio de uma medição, o resultado sai com a loudness do arquivo dele, sem aviso;
   - com cargas seguidas, a medição falha; no celular, às vezes travava até o limite de 3 min;
   - o fluxo repete o último resultado para quem começa a escutar, então uma medição nova pode receber a anterior.
4. **Ganho fixo, como o ReplayGain:**
   - alvo de −18 LUFS, a referência do ReplayGain 2.0;
   - o pico depois do ganho não passa de −1 dBTP: se passar, o ganho diminui;
   - fica entre −12 e +12 dB (+12 é o máximo do `volume-gain` do mpv);
   - entra no `volume-gain` do mpv. É uma multiplicação: sem compressão, sem limitador e sem reamostrar.
5. **Modos, em Ajustes → "Nivelar volume":** por faixa (o padrão), por álbum ou desligado.
   - No modo álbum, todas as faixas do álbum recebem o mesmo ganho, e o álbum mantém as diferenças entre elas.
   - A loudness do álbum é a média da energia das faixas medidas, pesada pela duração. O pico é o maior do álbum.
6. **O ganho muda na troca de faixa, nunca no meio dela.**
   - A exceção é a faixa que começou sem medição: recebe o ganho uma vez, quando a medição dela termina.
   - Os pedidos de ganho rodam um de cada vez, na ordem em que chegam, e só valem para a faixa que ainda toca. Assim um cálculo antigo não passa por cima de um novo.
7. **Faixa sem medição** (nova, ou que não deu para medir):
   - recebe o ganho da faixa típica da biblioteca, a mediana das medidas;
   - esse ganho só abaixa o volume, porque o pico da faixa é desconhecido;
   - sem isso, ela tocaria uns 8–10 dB mais alta que as faixas medidas, porque quase toda música atual fica bem acima de −18 LUFS;
   - no modo álbum, ela recebe o ganho do álbum se outras faixas dele já foram medidas.
8. **O que se mede primeiro:**
   - a faixa atual e as 4 seguintes da fila, mesmo com a tela apagada;
   - o resto da biblioteca, só com o app na tela, mesmo visível sem o foco. Com a tela apagada, o HyperOS encerra apps que gastam mais de 2% de CPU por 25 min.
9. **O banco guarda como mediu:**
   - o método (`loudness_method`): quando muda, todas as faixas são medidas de novo. A primeira versão instalada no celular ainda usava a medição nativa;
   - a revisão do medidor (`loudness_revision`): quando sobe, só as faixas que não deu para medir são medidas de novo;
   - ao abrir, o app registra no log quantas faixas estão medidas, sem medição e a medir (só números).
10. **As tags ReplayGain ficam desligadas.** Já é o padrão do mpv e do `mpv_audio_kit`. A medição própria vale para todos os arquivos, com ou sem tag, sempre na mesma referência.

## Consequências

- (+) **Mede igual ao FFmpeg** (`ffmpeg -af ebur128=peak=true`): nos arquivos de teste, a loudness ficou a até 0,05 LU e o pico a até 0,03 dB.
- (+) **Não se mistura com o player principal.** Com ele abrindo um arquivo a cada 150 ms durante as medições, os resultados mudaram no máximo 0,05.
- (+) **A dinâmica da música fica intacta:** o ganho é fixo, e o arquivo toca no formato e na taxa dele.
- (−) **Medir custa tempo de CPU.** No PC, leva 1,3–2,2 s por arquivo de 3–5 min, cerca do dobro da medição nativa. No celular (POCO X5), leva 4,2–4,8 s por faixa em média, e a mais lenta levou 13 s. A biblioteca de 406 faixas levou ~30 min com o app na tela, uma vez só.
- (−) **Uma faixa nova toca com o ganho da faixa típica até ser medida.** A medição dela passa na frente e leva alguns segundos; depois, o volume se ajusta uma vez.
- (−) **Um segundo mpv fica na memória** depois da primeira medição.
- (−) **23 das 406 faixas do celular não dão para medir, todas por arquivo estragado:**
  - 8 arquivos vazios (0 bytes): 6 `.opus` e 2 `.m4a`, que o MediaStore registra como `audio/mpeg`;
  - 15 `.m4a` que o próprio Android não lê (o MediaStore fica sem a duração). São áudios do YouTube ("produced by Google Inc.") remuxados por algum app de download (`Lavf59.27.100`) num MP4 fragmentado mal finalizado. As caixas `moof`, `traf` e `trun` ficaram com tamanho 0, e o `data_offset` do `trun` aponta para o cabeçalho do `mdat`, 8 bytes antes do áudio;
  - com esses números acertados numa cópia, o FFmpeg decodifica sem nenhum erro, então dá para consertar os arquivos (fica para a Fase 2);
  - até lá, elas recebem o ganho da faixa típica, e o log registra o formato e o motivo de cada falha, sem nomes.
- (−) **O log do FFmpeg é global no processo.** O mpv entrega as mensagens `ffmpeg/*` de qualquer instância à primeira criada, o player principal. Medir os 15 `.m4a` estragados gerou ~184 mil erros de decodificação no console dele. Por isso o `MpvAudioEngine` imprime só os 3 primeiros erros de log de cada faixa.
- (−) **Depende do rótulo interno que o `mpv_audio_kit` dá ao filtro** (`aek_ebur128_0`). Se o pacote mudar o rótulo, a medição devolve "não dá para medir", e os testes de integração acusam.
- A validar no celular, ouvindo: se o ganho entra no ponto certo da troca de faixa, inclusive sem pausa entre faixas (gapless).
- Pendente, com o OK do usuário: avisar o autor do `mpv_audio_kit` de que a medição nativa é uma só por processo.

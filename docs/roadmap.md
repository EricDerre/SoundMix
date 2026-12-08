# Roadmap do SoundMix

Cada fase só começa depois dos spikes que a destravam. Toda decisão importante vira um ADR em `docs/adr/`.

## Fase 0 — Ambiente e validação ✅

- [x] **S0** Instalar Flutter, Android Studio, SDK, NDK e emulador; `flutter doctor -v`; "olá mundo" rodando no Windows (VS 2026), no emulador e no celular real (POCO X5 5G). ✅ 26/11/2026 — [resultados](../spikes/s0_hello/RESULTADOS.md).
- [x] **S1** Downloader no Windows (yt-dlp + Deno): uma faixa e uma playlist do YT Music. ✅ 26/11/2026 — [resultados](../spikes/s1-ytdlp-windows/RESULTADOS.md), [ADR 0001](adr/0001-downloader-windows.md)
- [x] **S2** Downloader no Android (`youtubedl-android` 0.18.1 + QuickJS) no seu celular. ✅ 26/11/2026 — 20/20 faixas, ~18–21 s por faixa — [resultados](../spikes/s2_ytdlp_android/RESULTADOS.md), [ADR 0004](adr/0004-downloader-android.md)
- [x] **S3** Motor do player: `mpv_audio_kit` × `media_kit` no Android e no Windows. ✅ 26/11/2026 — [resultados](../spikes/s3_harness/RESULTADOS.md), [ADR 0002](adr/0002-motor-de-audio.md): vence o `mpv_audio_kit`; no celular, segundo plano com tela apagada e soneca forçada sem falhas. ✅ 27/11/2026, CPU contra o Musicolet com a tela apagada: com o AAudio em economia de energia, o áudio do sistema gasta o mesmo; o processo do app gasta ~3,4× (12,7% contra ~3,7% de um núcleo), ~2/3 no mpv e ~1/3 no Flutter/Dart → otimizar na Fase 1.
- [x] **S4** Assinatura do Shazam em Dart. ✅ 26/11/2026 com 19 trechos degradados artificialmente — [resultados](../spikes/s4_shazam/RESULTADOS.md), [ADR 0003](adr/0003-reconhecimento.md). ✅ 27/11/2026 com microfone real: celular 13/13, PC 6 de 7 — [resultados](../spikes/s4_mic/RESULTADOS.md).
- [x] **S7** Tela de bloqueio própria: abrir o player por cima do bloqueio quando a tela apaga com música tocando. ✅ 27/11/2026 — [resultados](../spikes/s7_lockscreen/RESULTADOS.md), [ADR 0005](adr/0005-tela-de-bloqueio.md): funciona no emulador Android 16 e no celular, até em Flutter a 60 quadros/s, mas no Xiaomi exige 2 ou 3 permissões. **Decisão:** visualizador só no app; no bloqueio, os controles de mídia do sistema.
- [x] ADRs: [0002 motor de áudio](adr/0002-motor-de-audio.md), [0004 downloader no Android](adr/0004-downloader-android.md), [0003 reconhecimento](adr/0003-reconhecimento.md), [0005 tela de bloqueio](adr/0005-tela-de-bloqueio.md).

## Fase 1 — Fundação + player offline (estilo Musicolet) ← atual

Estrutura do projeto, banco (`drift`), leitura da biblioteca (MediaStore no Android, pastas no Windows), filas, reprodução em segundo plano (AAudio em economia de energia, sem atualizações de posição com a tela apagada, buffer de áudio maior, app quieto quando pausado; medir por thread contra o Musicolet), notificação e controles padrão na tela de bloqueio, SMTC no Windows, temas e layouts, mini-player, letras (LRC + LRCLIB), timer, EQ com presets, ReplayGain, visualizador dentro do app.

Etapas (começada em 27/11/2026):

1. [x] **S8 — biblioteca e banco** (validação). Testes no PC e no celular:
   - tags lidas em Dart puro (`audio_metadata_reader`, MIT) nos formatos da biblioteca;
   - `drift` (SQLite) com 20 mil faixas e busca que ignora acentos;
   - lista grande na tela com Riverpod;
   - lista de músicas do MediaStore no Android.

   ✅ 27/11/2026, no PC e no celular, com a biblioteca real do celular — [resultados](../spikes/s8_library/RESULTADOS.md), [ADR 0006](adr/0006-biblioteca-banco-tags.md).
   - No celular: busca sem acento em até 14 ms com 20 mil faixas; MediaStore em 33 ms.
   - Tags: 31 ms por arquivo na primeira leitura e 2,6 ms depois. 2,2% dos arquivos falharam, e esses entram com o MediaStore como reserva.
   - Lista: lisa a 60 Hz com uma linha leve própria; o `ListTile` padrão perdia quadros.
2. [x] **Esqueleto do app** na raiz do repositório:
   - `lib/core` e `lib/features`;
   - a interface `AudioEngine` com o `mpv_audio_kit`;
   - banco v1 e configurações;
   - identificador `io.github.ericderre.soundmix`.

   No Windows, em 27/11/2026: 15 testes e o teste de integração passam (achou e tocou as músicas de teste com o mpv). O app já tem:
   - a lista de músicas e a varredura incremental;
   - tocar a partir da lista e o mini-player;
   - o tema em Ajustes e o motor do Flutter que sobrevive à tela no Android.

   ✅ No celular, em 01/12/2026, com o APK de lançamento e a biblioteca real:
   - o pedido de permissão, a lista e o tocar funcionaram;
   - a música continuou depois do "Voltar" e de tirar o app dos recentes, no mesmo processo e com o serviço de reprodução ativo;
   - o mini-player voltou ao reabrir;
   - o pausar pela notificação funcionou;
   - nenhum erro no log.
3. [x] **Biblioteca:** varredura incremental (MediaStore no Android, pastas no Windows), capas em cache, abas (Músicas, Álbuns, Artistas, Pastas, Gêneros) e busca.

   ✅ 01/12/2026. O que entrou:
   - banco v2 (chave de álbum e capas), com a migração testada e já aplicada no banco real do celular;
   - capas por álbum, em duas miniaturas;
   - as cinco abas, as páginas de álbum, artista, pasta e gênero, e a busca sem acentos;
   - pastas da biblioteca e "Reler a biblioteca" nos Ajustes;
   - o medidor de quadros (`SOUNDMIX_FRAME_STATS`).

   No celular, com a biblioteca real (406 arquivos, 163 álbuns):
   - abrir o app confere tudo em 0,26 s;
   - reler tudo leva 3,4 s nas tags (4 isolates) e 20–27 s nas capas (153 achadas);
   - a rolagem com capas perde 0–3% dos quadros na lista e 0–4% na grade.

   Pendente:
   - capas mais rápidas: ~0,65 s por álbum em Dart puro; dá para usar a decodificação nativa ou as miniaturas do próprio Android;
   - testar o seletor de pastas no Windows.
4. [x] **Player e filas:**
   - filas estilo Musicolet e gapless;
   - retomar de onde parou, aleatório e repetir;
   - mini-player e tela do player;
   - controles do sistema: notificação, tela de bloqueio e SMTC. O `mpv_audio_kit` já traz a sessão de mídia (Media3 no Android).
   - botões do fone.

   ✅ 08/12/2026. Como ficou:
   - **Fila no app:** o `QueuePlayer` guarda a fila inteira, e o mpv recebe só a anterior, a atual e a próxima. Isso mantém o gapless e os botões do sistema, com filas de qualquer tamanho.
   - **Comandos:** próxima e anterior da notificação, da tela de bloqueio e do fone chegam como comandos para o app.
   - **Banco v3:** até 20 filas guardadas, cada uma com a faixa e o ponto em que parou. O app retoma a última ao abrir.
   - **Tela do player:** repetir (desligado, a fila ou esta música) e embaralhar.
   - **Aba Fila:** reordenar, tirar, pular e trocar entre as filas. Os Ajustes foram para a engrenagem no topo (no Windows, ficam na barra lateral).
   - **Nas faixas:** "Tocar a seguir", "Adicionar à fila", "Ir para o álbum/artista", e o botão "Aleatório" nas listas.

   No celular, tudo isso funcionou, inclusive a notificação, a tela de bloqueio e os botões do fone: 1 toque pausa, 2 toques e o "próxima" do Bluetooth avançam. No Windows, o teste de integração confirmou com o mpv de verdade que a fila avança sozinha no fim da faixa.
5. [ ] **Bateria:**
   - posição só com o app visível. Hoje o `mpv_audio_kit` manda a posição até 30 vezes por segundo mesmo sem ninguém ouvindo, e é isso que acorda o Flutter/Dart com a tela apagada;
   - buffer de áudio maior;
   - app quieto quando pausado;
   - medir de novo por thread contra o Musicolet.
6. [ ] **Som:**
   - EQ com presets;
   - ReplayGain: o `mpv_audio_kit` já aplica o das tags;
   - timer de desligamento.
7. [ ] **Letras:** LRC embutida ou ao lado do arquivo, e LRCLIB (online, opcional).
8. [ ] **Aparência:** temas (claro, escuro, AMOLED, cor da capa), layouts do player, visualizador no app e layout de desktop no Windows.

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

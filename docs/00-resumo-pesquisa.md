# SoundMix — Resumo da pesquisa e validação

> Data: 26/11/2026 · Status: pesquisa concluída, **nada implementado ainda** · Próximo passo: Fase 0 (instalar o ambiente + spikes de validação)
>
> Detalhes e fontes de cada tema em [`pesquisa/`](pesquisa/). Plano em [`roadmap.md`](roadmap.md).

## Veredito por área

| Área | Dá para fazer 100% grátis? | Risco | Caminho recomendado | Detalhes |
|---|---|---|---|---|
| Base Android + Windows | Sim | Baixo | Flutter (~3.50; reconhece o VS 2026 desde a 3.38.2) | [01](pesquisa/01-ambiente.md) |
| Downloader YouTube / YT Music | Sim | **Alto** | yt-dlp local + runtime JavaScript (Deno no PC, QuickJS no Android) | [02](pesquisa/02-downloader.md) |
| Player estilo Musicolet | Sim | Baixo–médio | `mpv_audio_kit` (candidato) ou `media_kit` — decidir no spike | [03](pesquisa/03-player-audio.md) |
| Visualizador | Sim, com limites do Android | Médio | FFT do próprio motor; a notificação do sistema não anima | [03](pesquisa/03-player-audio.md) |
| Tags automáticas dos downloads | Sim | Baixo | Metadados do YT Music → MusicBrainz → AcoustID; letras no LRCLIB | [04](pesquisa/04-reconhecimento.md) |
| Reconhecimento tipo Shazam | Sim, mas por API **não oficial** | **Alto** | Assinatura do Shazam (algoritmo do SongRec) portada para Dart | [04](pesquisa/04-reconhecimento.md) |
| Studio: BPM, tom, afinação | Sim | Médio | Beat This! (MIT) + algoritmos próprios de tom e afinação | [05](pesquisa/05-studio.md) |
| Studio: pitch/tempo em tempo real | Sim | Médio | Signalsmith Stretch (MIT) | [05](pesquisa/05-studio.md) |
| Studio: isolar instrumentos | Sim | Médio no PC, **alto no celular** | HTDemucs 4 ou 6 stems em ONNX (MIT), rodando no PC por padrão | [05](pesquisa/05-studio.md) |
| Conversa PC ↔ celular | Sim | Médio | mDNS + HTTPS/WebSocket local + pareamento por QR | [06](pesquisa/06-sync.md) |
| Distribuição | Sim, fora da Play Store | Médio | APK/ZIP no GitHub; ADB ou conta gratuita de "distribuição limitada" | [07](pesquisa/07-distribuicao-licencas.md) |
| Ferramentas de desenvolvimento | Sim | — | Plugin oficial Dart and Flutter + mobile-mcp | [08](pesquisa/08-ferramentas-dev.md) |

## O que a pesquisa corrigiu na proposta do Gemini

1. **Faltou o ponto mais crítico do downloader.** Desde o yt-dlp 2025.11.12, o YouTube exige um runtime JavaScript externo (Deno, Node, Bun ou QuickJS). No Android não existe Deno; a `youtubedl-android` passou a embutir **QuickJS** (versão 0.18.1, nov/2025), mas a biblioteca está **parada há 1 ano** e tem um bug aberto de lentidão ao carregar o QuickJS (out/2026). Precisa ser testada no seu celular antes de tudo.
2. **"Melhor qualidade" não é MP3 320.** Para contas comuns, o YouTube entrega no máximo Opus ~130–160 kbps (formato 251) ou AAC 128 kbps. Converter para MP3 320 só aumenta o arquivo e perde um pouco de qualidade. O certo é guardar o fluxo original (remux para `.opus`, sem recodificar).
3. **Fingerprint em todo download é desnecessário.** Faixas do YT Music já vêm com título, artista, álbum e ano pelo yt-dlp. Chromaprint/AcoustID fica como plano B (e exige chave gratuita, só para uso não comercial).
4. **ShazamIO é Python, e AudD/ACRCloud são pagos.** A alternativa grátis é gerar a assinatura do Shazam no próprio app (algoritmo do SongRec, GPL-3.0). Funciona hoje, mas é API não oficial.
5. **Essentia é AGPL e pesada para Android** (e os modelos dela são não comerciais e sem derivados). Melhor: Beat This! (MIT) para batidas/BPM + algoritmos próprios para tom e afinação.
6. **Demucs no celular é mais pesado que "1–2 min".** Num Galaxy S23 Ultra, com GPU, leva ~21 s por minuto de música e ~1,9 GB de RAM; o modelo tem 136–300 MB. Em celular intermediário pode levar vários minutos ou faltar memória → separar no PC por padrão.
7. **`media_kit` está sem release há ~11 meses.** Surgiu o `mpv_audio_kit` (versão de 2 dias atrás), com FFT, EQ e controles de mídia no Android e no Windows — promissor, mas jovem.
8. **Ponto novo (Brasil).** A verificação de desenvolvedor do Google vale aqui desde **30/09/2026**. Instalar via ADB continua livre; há conta gratuita para hobbistas e um "fluxo avançado" (espera única de 24 h).

## Riscos críticos e como vamos tratar

| Risco | Impacto | Mitigação |
|---|---|---|
| YouTube muda e o download quebra | Alto e recorrente | Atualizar o yt-dlp de dentro do app (stable/nightly); sem cookies; pausas em playlists grandes |
| `youtubedl-android` abandonada / QuickJS lento | Alto no Android | Spike S2; plano B: Chaquopy + yt-dlp + JS no V8 do sistema (`androidx.javascriptengine`); plano C: o celular pede ao PC |
| API do Shazam deixa de funcionar | Médio | Isolar atrás de interface; fila offline; chave própria opcional de AudD/ACRCloud |
| Motor de áudio jovem (`mpv_audio_kit`) | Médio | Interface `AudioEngine`; plano B `media_kit` |
| Separação de stems no celular | Médio | PC por padrão; modelos baixados sob demanda; celular só se aguentar |
| Instalação no Android (verificação do Google) | Baixo para uso pessoal | ADB / conta gratuita de distribuição limitada |

## Decisões que dependem de você

1. ✅ **"Barra de tarefas do celular" = notificação/barra de status** (decidido em 26/11/2026). O Android 13+ desenha esses controles sozinho e não deixa animar → a notificação terá o player de mídia do sistema o mais rico possível ([03](pesquisa/03-player-audio.md)). ✅ **Visualizador só no app; no bloqueio, os controles de mídia do sistema** (decidido em 27/11/2026, depois do spike S7). A tela de bloqueio própria funcionou, mas no Xiaomi exige 2 ou 3 permissões, então fica como opção futura ([ADR 0005](adr/0005-tela-de-bloqueio.md)).
2. ~~Código aberto ou privado?~~ ✅ **Decidido em 26/11/2026: GPL-3.0-or-later** ([LICENSE](../LICENSE)).
3. ~~Aceita o Shazam não oficial?~~ ✅ **Decidido em 26/11/2026: sim** ([ADR 0003](adr/0003-reconhecimento.md)).
4. **Qual é o seu celular (modelo e versão do Android)?** Isso define as metas de desempenho (stems, downloads) e onde rodam os testes.

## Próximo passo — Fase 0 (validação prática)

- **S0** Instalar Flutter, Android Studio/SDK/NDK/emulador; `flutter doctor`; "olá mundo" no Windows e no celular.
- **S1** yt-dlp + Deno no Windows: uma faixa e uma playlist do YT Music.
- **S2** `youtubedl-android` + QuickJS no seu celular: tempo por faixa e taxa de sucesso.
- **S3** `mpv_audio_kit` × `media_kit`: segundo plano, gapless, formatos, FFT, EQ, bateria.
- **S4** Assinatura do Shazam em Dart: 10 gravações reais.

Cada spike termina com um registro de decisão (ADR) em `docs/adr/`.

# 04 — Reconhecimento e metadados automáticos

São dois problemas diferentes:

1. **Identificar e organizar o que foi baixado** (tags, capa, letra, duplicados): fácil e gratuito.
2. **Reconhecer o que está tocando ao redor** ("tipo Shazam"): gratuito só via API não oficial.

## 1. Pipeline de metadados (downloads e biblioteca)

1. **Veio do YT Music (faixa "Topic")?** Usar título, artista, álbum e ano do yt-dlp. Capa = thumbnail recortada em quadrado.
2. **Não veio?** Heurística no título ("Artista - Música (Official Video)") → busca no **MusicBrainz** (gratuito; média de 1 requisição/s por IP; exige um User-Agent que identifique o app) → capa no **Cover Art Archive**.
3. **Sem pistas, ou para confirmar:** **Chromaprint** (impressão digital do arquivo inteiro, LGPL) + **AcoustID** (gratuito para uso não comercial; exige registrar uma chave de aplicativo gratuita; tem limite de taxa).
4. **Letras:** **LRCLIB** — gratuito, sem chave, com letras sincronizadas (LRC); busca por faixa + artista + álbum + duração.
5. **Duplicados:** mesmo ID do YouTube (`--download-archive`) + impressões digitais Chromaprint muito parecidas.
6. **Organização:** `Music/SoundMix/<Artista>/<Álbum>/<Nº> <Título>.opus`, com tags e capa embutidas. O banco do app guarda a origem (URL/ID) para baixar de novo se precisar.

Chromaprint/AcoustID funcionam com o arquivo completo, **não** com trechos gravados pelo microfone.

## Validação prática (spike S4, 26/11/2026)

Detalhes em [`spikes/s4_shazam/RESULTADOS.md`](../../spikes/s4_shazam/RESULTADOS.md) e [ADR 0003](../adr/0003-reconhecimento.md).
- ✅ Porte do SongRec para Dart funcionando: o áudio foi localizado no segundo exato em todos os 14 trechos sem aceleração, inclusive com SNR 0 dB, 5 s de áudio e filtro de celular; nenhum falso positivo em ruído e tom puro.
- ⚠️ Músicas da NCS às vezes vêm com o nome de uma obra derivada (problema do catálogo do Shazam).
- ❌ Versões aceleradas (até 1%) não são reconhecidas.
- ⏱️ Assinatura ~0,1 s no PC; resposta do Shazam ~0,3 s.

## 2. Reconhecimento estilo Shazam

| Opção | Custo | Qualidade | Observações |
|---|---|---|---|
| **Shazam via API não oficial** (algoritmo de assinatura do SongRec / vibra / shazamio) | Grátis | Excelente (catálogo do Shazam) | Não oficial: pode quebrar ou ser bloqueada, e viola os termos da Apple. Ativa em out/2026 (SongRec atualizado em 30/10/2026; shazamio 0.9.0 em 26/10/2026). Usa ~12 s de áudio. Código de referência GPL-3.0 |
| AudD / ACRCloud | Pago (testes limitados) | Excelente | Fora do "100% gratuito" |
| AcoustID com microfone | Grátis | Ruim para trechos com ruído | Feito para arquivos inteiros |
| Impressão digital local | Grátis | Boa, mas só reconhece o que já está na sua biblioteca | Útil offline |

Referência de app pronto: o **Audile** (Android, Kotlin, GPL-3.0) integra Shazam, AudD e ACRCloud e guarda a gravação para reconhecer quando a internet voltar.

### Recomendação

- Gerar a assinatura em **Dart puro**, portando o algoritmo do SongRec (reamostrar para 16 kHz mono → FFT → picos por faixa de frequência → assinatura binária), e fazer a requisição HTTP pelo app. Roda igual no Android e no Windows, sem binário nativo.
- Fila offline: grava ~12 s e reconhece depois, se estiver sem internet.
- Fontes de áudio: microfone (Android e Windows) e **áudio interno**. No Android 10+ isso usa `AudioPlaybackCapture` (pede o consentimento de "captura de tela" a cada sessão, e alguns apps bloqueiam a captura); no Windows, WASAPI loopback.
- Resultado → histórico + botão **"Baixar"** (busca no YT Music por título + artista e manda para o downloader).
- Se a API cair: chave própria opcional de AudD/ACRCloud (só se o usuário quiser colar uma) + reconhecimento local na própria biblioteca.

## Spike S4 (Fase 0)

Portar a geração da assinatura para Dart e testar com 10 gravações reais (taxa de acerto e tempo de resposta).

## Fontes

- [SongRec](https://songrec.fossplant.re/) · [shazamio (PyPI)](https://pypi.org/project/shazamio/) · [vibra (C++)](https://github.com/BayernMuller/vibra)
- [Audile / MusicRecognizer](https://github.com/aleksey-saenko/MusicRecognizer)
- [AcoustID](https://acoustid.org) · [MusicBrainz — limite de taxa](https://musicbrainz.org/doc/MusicBrainz_API/Rate_Limiting) · [Chromaprint](https://github.com/acoustid/chromaprint)
- [LRCLIB](https://lrclib.net)

# ADR 0003 — Reconhecimento de músicas: assinatura do Shazam gerada em Dart

- **Status:** aceito (usuário aprovou usar a API não oficial em 26/11/2026); falta validar com microfone real
- **Data:** 26/11/2026
- **Validação:** [spike S4](../../spikes/s4_shazam/RESULTADOS.md)

## Contexto

O SoundMix deve reconhecer músicas tocando no ambiente (microfone) ou no próprio aparelho (áudio interno), de graça. AudD e ACRCloud são pagos; Chromaprint/AcoustID não funcionam com trechos gravados. A única opção gratuita com catálogo grande é a API não oficial do Shazam, que exige gerar a assinatura no formato dele.

## Decisão

1. Gerar a assinatura em **Dart puro**, portada do SongRec (GPL-3.0), e consultar `amp.shazam.com/discovery/v5` com a localização fixa do SongRec (nenhum dado do usuário).
2. Capturar **~12 s** (no mínimo 5 s) de áudio mono a 16 kHz: microfone no Android e no Windows; áudio interno via `AudioPlaybackCapture` (Android 10+) e WASAPI loopback (Windows).
3. Tudo atrás da interface `Recognizer`, com **fila offline** (grava e reconhece quando houver internet) e limite de ritmo (nunca consultas em rajada; tratar HTTP 429).
4. Usar a resposta: ISRC → MusicBrainz para metadados exatos; link do YouTube Music → downloader; `offset` → letra sincronizada (LRCLIB).
5. Interface preparada para erro de catálogo: mostrar o resultado, permitir corrigir ou buscar "outras versões".
6. Plano B se a API cair: chave própria opcional (AudD/ACRCloud) colada pelo usuário e reconhecimento local na própria biblioteca.

## Consequências

- (+) Gratuito, rápido (assinatura ~0,1 s no PC; resposta ~0,3 s) e robusto a ruído forte e a microfone de celular nos testes simulados.
- (+) Sem código nativo: o mesmo código roda no Android e no Windows.
- (−) API não oficial: pode quebrar ou bloquear a qualquer momento; o app precisa degradar com elegância.
- (−) O código é derivado de GPL-3.0: distribuir o SoundMix exige licença GPL-3.0 (decisão de licença ainda em aberto com o usuário).
- (−) Versões aceleradas ("sped up") não são reconhecidas, e músicas da NCS podem vir com o nome de obras derivadas.

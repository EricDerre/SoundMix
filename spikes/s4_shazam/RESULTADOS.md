# Spike S4 — Reconhecimento tipo Shazam (assinatura em Dart)

**Data:** 26/11/2026 · **Status:** ✅ funciona com áudio degradado artificialmente · ✅ com microfone de verdade em 27/11/2026 ([S4 com microfone real](../s4_mic/RESULTADOS.md))

## O que foi feito

- `lib/` — porte em **Dart puro** do fingerprinting do [SongRec](https://github.com/marin-m/SongRec) (GPL-3.0, atualizado em 25/11/2026): gerador de assinatura (FFT 2048 com janela de Hanning, espalhamento de picos, 4 faixas de 250 Hz a 5,5 kHz), formato binário com CRC-32 e cliente da API **não oficial** do Shazam. Roda igual no Android e no Windows, sem código nativo (usa o pacote `fftea`, MIT).
- `test/` — 6 testes: CRC-32 conferido com o valor de referência do zlib, cabeçalho idêntico ao do SongRec, ida e volta da assinatura, rejeição de assinaturas truncadas e gerador com um acorde sintético. Todos passam.
- `tool/` — gera os casos de teste: trechos de 12 s (e um de 5 s) em mono 16 kHz, com ruído rosa numa relação sinal/ruído exata, filtro imitando microfone de celular (300–3400 Hz, −20 dB), eco e aceleração.
- `bin/batch.dart` — roda os casos, consulta o Shazam com 3 s de intervalo e mede tudo.

## Resultados (19 consultas)

| Caso | Condição | Resultado |
|---|---|---|
| On & On (Cartoon, Jéja, Daniel Levi) | ruído rosa, SNR 10 dB | ✅ correto, no segundo exato (60,0 s) |
| Heart over Mind (Alan Walker, Daya) | ruído, **SNR 5 dB** | ✅ correto (60,0 s) |
| Invincible (Deaf Kev) | eco + ruído SNR 10 dB | ✅ correto (120,0 s) |
| Spectre 2.0 (Alan Walker, Steve Aoki, Lonely Club) | "microfone de celular" + ruído SNR 15 dB | ✅ correto (80,0 s) |
| Welcome to Walkerworld (Alan Walker) | limpo | ✅ correto (40,0 s) |
| Fade (Alan Walker) — 6 trechos | limpo, início, **5 s**, SNR 10, **SNR 0**, celular | ⚠️ a assinatura casou **sempre no segundo exato**, mas o catálogo devolve "Stoop the Rapper - Faded", uma faixa derivada com o mesmo instrumental |
| Hope (Tobu) — 3 trechos | celular, limpo aos 30 s e aos 90 s | ⚠️ casou sempre no ponto coerente, mas o catálogo devolve "Pro Mentality - My Favourite Game", coletânea que contém Hope |
| Fade acelerado 1%, 2% e 3% | velocidade e tom alterados | ❌ sem resultado (versões "sped up" não são reconhecidas) |
| Ruído puro / tom de 440 Hz | negativo | ✅ nenhum falso positivo |

**Leitura:** a assinatura está correta. Em todos os trechos sem aceleração o áudio foi localizado no ponto certo, mesmo com ruído tão alto quanto a música (SNR 0 dB), só 5 s de áudio ou filtro de celular. Os dois "erros" de nome são do **catálogo do Shazam** com músicas da NCS, que aparecem em muitas obras derivadas.

## Desempenho

- Assinatura: **~85–110 ms** para 12 s de áudio e **44 ms** para 5 s no PC (JIT e AOT parecidos). No celular, estimar 2–4× isso.
- Resposta do Shazam: **199–632 ms** (mediana ~340 ms); assinatura de 1,8–10 KB.
- Nenhum bloqueio (HTTP 429) nas 19 consultas, com 3 s de intervalo.

## O que a resposta traz (útil para o app)

`matches[].offset` (segundo exato na música → letra sincronizada), `timeskew`/`frequencyskew`, título, artista(s), **ISRC** (busca exata no MusicBrainz), gênero, capa em alta resolução e cor de fundo, seção SONG (álbum, gravadora, data de lançamento) e links para **YouTube Music**, Spotify, Deezer e Apple Music. O link do YouTube Music alimenta direto o botão "Baixar".

## Riscos e pendências

- API **não oficial**: pode mudar ou bloquear sem aviso (mitigação no ADR 0003).
- Licença: o porte deriva do SongRec, então este código é **GPL-3.0**. Se o SoundMix for distribuído, precisa ser GPL-3.0.
- Testar com **gravação real de microfone** (no celular e no PC), com acústica de ambiente e controle automático de ganho.
- Na interface: mostrar "versões parecidas" e permitir corrigir o resultado (problema das músicas derivadas).

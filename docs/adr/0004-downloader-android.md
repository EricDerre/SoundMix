# ADR 0004 — Downloader no Android: youtubedl-android + QuickJS

- **Status:** aceito
- **Data:** 26/11/2026
- **Validação:** [spike S2](../../spikes/s2_ytdlp_android/RESULTADOS.md) (POCO X5 5G, HyperOS 1.0/Android 14)

## Contexto

O celular precisa baixar sozinho, sem o PC. O yt-dlp exige um runtime JavaScript para o YouTube; Deno não existe para Android. As opções eram a `youtubedl-android` (Python + yt-dlp + QuickJS embutidos, parada desde nov/2025), Chaquopy + V8 do sistema (plano B) ou delegar ao PC.

## Decisão

1. Usar a **youtubedl-android 0.18.1** (`library` + `ffmpeg`), chamada pelo app via canal de plataforma (Kotlin ↔ Dart), com o QuickJS que ela já configura.
2. **Atualizar o yt-dlp dentro do app** (canal stable; nightly opcional) na primeira execução e periodicamente.
3. Baixar playlists e filas **numa única chamada por lote** (≈18 s por faixa contra ≈21 s faixa a faixa), em serviço de primeiro plano/trabalho de transferência iniciado pelo usuário.
4. Mesma configuração do Windows (ADR 0001): Opus original remuxado, tags e capa; o app regrava/complementa as tags.
5. Build: `useLegacyPackaging = true`, permissão `INTERNET` e regras `-keep` do R8 para `com.yausername.**` e Jackson.
6. Planos B mantidos no papel: fork da biblioteca; Chaquopy + V8 (`androidx.javascriptengine`); delegar ao PC pela rede local.

## Consequências

- (+) 20/20 downloads no celular real, com tags e capa corretas, sem nenhum serviço externo.
- (−) APK arm64 cresce de ~24 para ~58–61 MB.
- (−) ~18–21 s por faixa (PC com Deno: ~12 s); playlists grandes levam minutos — fazer em segundo plano com progresso.
- (−) Biblioteca parada: risco de manutenção assumido (licença GPL-3.0 permite fork).

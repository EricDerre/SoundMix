# 07 — Distribuição, custos e licenças

## Android

- **Google Play: não.** A loja não aceita apps que baixam do YouTube (violam os termos do YouTube).
- **Verificação de desenvolvedor do Google:** em vigor desde **30/09/2026 no Brasil** (também Indonésia, Singapura e Tailândia; global em 2027), para aparelhos certificados com Android 8+.
  - **Instalação via ADB** (cabo ou depuração sem fio, a partir do PC) **continua isenta e igual**. É o que usaremos no desenvolvimento (`flutter run` / `adb install`).
  - **Conta de "distribuição limitada": gratuita**, sem documento de identidade (pede conta Google com verificação em duas etapas, perfil de pagamentos com nome legal e endereço, e um e-mail de contato). Feita para estudantes e hobbistas compartilharem com até ~20 aparelhos (uma página oficial diz 50 — confirmar).
  - **Fluxo avançado** para instalar apps de desenvolvedor não verificado: ativar o modo desenvolvedor → confirmação → reiniciar → **espera única de 24 h** → biometria/PIN. Depois vale por 7 dias ou indefinidamente, com o aviso "Instalar mesmo assim".
  - Conta completa (US$ 25 + verificação de identidade): **não é necessária** para nós.
  - O FAQ oficial é ambíguo sobre APKs instalados fora de lojas nesse prazo → vamos validar no seu aparelho.
- O APK vai para o GitHub Releases (grátis), e o app pode procurar atualizações lá.

## Windows

- ZIP portátil ou instalador Inno Setup (gratuito).
- Sem assinatura de código, o SmartScreen avisa na primeira execução ("Mais informações → Executar assim mesmo"). Assinatura confiável é paga; existem programas gratuitos para projetos open source (ex.: SignPath Foundation — verificar).

## Custos

Zero: Flutter, Android SDK, VS Build Tools, GitHub, Hugging Face (modelos), AcoustID (chave gratuita, não comercial), MusicBrainz, LRCLIB, Tailscale (plano pessoal), yt-dlp, Deno, FFmpeg, QuickJS.

## Termos de uso (resumo honesto)

- Baixar do YouTube viola os Termos do YouTube (exceto onde ele mesmo oferece download). É uso pessoal, por sua conta. **Não usar cookies nem conta Google no downloader** (risco de bloquear a conta) e não redistribuir as músicas.
- A API do Shazam usada é não oficial (termos da Apple): pode parar sem aviso.

## Licenças dos componentes

| Componente | Licença |
|---|---|
| yt-dlp | Unlicense (domínio público) |
| youtubedl-android | GPL-3.0 |
| Deno · QuickJS / QuickJS-NG · Chaquopy | MIT |
| FFmpeg | LGPL-2.1+ (GPL se compilado com bibliotecas GPL) |
| libmpv | LGPL-3+ (a build GPL inclui o Rubber Band) |
| mpv_audio_kit | BSD-3 |
| media_kit · flutter_soloud · Signalsmith Stretch | MIT |
| HTDemucs · Beat This! | MIT |
| Basic Pitch | Apache-2.0 |
| Chromaprint | LGPL-2.1 |
| SongRec · vibra (assinatura do Shazam) · Audile (referência) | GPL-3.0 |
| libKeyFinder | GPL-3.0 |
| Rubber Band | GPL-2+ ou comercial |
| Essentia | AGPL-3.0 (evitar) |

**Decisão (26/11/2026):** o SoundMix é **GPL-3.0-or-later** (código aberto) — ver [LICENSE](../../LICENSE) e as regras no `CLAUDE.md`. Isso permite usar componentes GPL (youtubedl-android, o algoritmo do SongRec — que é `GPL-3.0+` —, Rubber Band) e combina com "100% gratuito". Apache-2.0 (Basic Pitch) é compatível com GPL-3.0; modelos ou dados com cláusula não comercial ficam de fora.

## Fontes

- [Verificação de desenvolvedor Android — guia](https://developer.android.com/developer-verification/guides) · [FAQ](https://developer.android.com/developer-verification/guides/faq) · [distribuição limitada](https://developer.android.com/developer-verification/guides/limited-distribution) · [anúncio (jun/2026)](https://android-developers.googleblog.com/2026/06/android-developer-verification.html)

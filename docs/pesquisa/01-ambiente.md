# 01 — Ambiente de desenvolvimento

Verificado em 26/11/2026; ferramentas instaladas no mesmo dia (Fase 0, spike S0).

## Hardware

| Item | Valor | Implicação |
|---|---|---|
| CPU | AMD Ryzen 7 5800H (8 núcleos / 16 threads) | — |
| Virtualização | **WHPX instalado e utilizável** | Emulador Android com aceleração por hardware |
| GPU | NVIDIA GeForce GTX 1650 (4 GB) + Radeon integrada (+ adaptador virtual do Parsec) | Separação de stems via CUDA/DirectML no PC |
| RAM | 15,4 GB | Suficiente; evitar emulador + modelo Demucs ao mesmo tempo |
| Disco | C: ~285 GB livres antes da instalação | Sobra espaço |
| Windows | 11 Pro 25H2, Modo Desenvolvedor ligado | Necessário para plugins Flutter no Windows |

## Instalado

| Ferramenta | Versão | Onde |
|---|---|---|
| Flutter | 3.50.1 stable (Dart 3.14.0, DevTools 2.61.0); web desligado | `%USERPROFILE%\develop\flutter` |
| Android Studio | Rabbit 2 (2026.2.2.8); JBR = OpenJDK 25.0.4 | `%LOCALAPPDATA%\Programs\Android Studio` |
| Android SDK | cmdline-tools 15859902, platform-tools 37.0.3, platform android-36, build-tools 36.1.0, NDK 28.2.13676358, emulator 37.3.10 | `%USERPROFILE%\develop\android-sdk` |
| Emulador | AVD `soundmix_api36` (Android 16, x86_64, perfil Pixel 7) | `%USERPROFILE%\.android\avd` |
| yt-dlp | 2026.11.23 (inclui EJS 0.8.0 e mutagen) | `%USERPROFILE%\develop\tools\yt-dlp` |
| Deno | 2.9.8 | mesma pasta do yt-dlp (detecção automática) |
| QuickJS-NG | 0.18.0 (só para comparação) | `%USERPROFILE%\develop\tools\quickjs` |
| Já existiam | VS 2026 Build Tools 18.5 com C++, Git, Node.js, Python 3.14, FFmpeg 9.0.1, VS Code | — |

Todos os downloads vieram de fontes oficiais, com SHA-256 conferido. Os padrões do Flutter 3.50 são compileSdk/targetSdk 36, minSdk 24 e NDK 28.2.13676358.

`flutter doctor -v`: tudo verde (Flutter, Windows, Android toolchain com licenças aceitas, Visual Studio 2026, rede). O alvo web foi desligado, porque não faz parte do projeto.

## ⚠️ Isolamento do app Claude (MSIX)

O app Claude é um pacote MSIX. Processos iniciados por ele (inclusive os comandos que o Claude roda) têm as gravações redirecionadas:
- **Novas pastas/arquivos em `%APPDATA%` e `%LOCALAPPDATA%`** vão para `%USERPROFILE%\AppData\Local\Packages\Claude_pzs8sxrjxfjjc\LocalCache\...`, visíveis só dentro do app. Foi o que aconteceu com o primeiro SDK, depois movido para `develop\`.
- **Registro do usuário (HKCU)**, inclusive variáveis de ambiente, também é virtualizado.
- **Sockets AF_UNIX do Java** na pasta temporária falham (`Invalid argument: connect`), o que quebra o Gradle (`Unable to establish loopback connection`). Correção: `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=%USERPROFILE%\develop\tmp` (já incluída no `dev-env`).

Consequências e regras:
- SDKs, caches e ferramentas ficam em `%USERPROFILE%\develop\` (fora do AppData).
- As sessões do Claude carregam `tools/dev-env.ps1` (ou `tools/dev-env.sh`) antes de comandos Flutter/Android.
- Para usar as ferramentas **fora** do Claude (no seu terminal, no Explorer, no Android Studio), rode uma vez `tools/setup-user-env.ps1` num PowerShell normal.
- O `flutter config` e o "analytics desligado" feitos aqui valem só dentro do app; o script acima repete isso para o seu usuário.

## Observações

- Áudio, bateria e desempenho precisam ser testados num **celular real** (cabo USB ou depuração sem fio).
- O `sdkmanager` exibe um aviso: foi substituído pelo novo "Android CLI" (`android sdk …`), voltado para agentes; o `sdkmanager` continua funcionando.

## Fontes

- [Flutter — configurar desenvolvimento Windows](https://docs.flutter.dev/platform-integration/windows/setup) · [CHANGELOG do Flutter (suporte ao VS 2026 na 3.38.2)](https://github.com/flutter/flutter/blob/stable/CHANGELOG.md)
- [Lista oficial de versões do Android Studio (JetBrains)](https://plugins.jetbrains.com/docs/intellij/android-studio-releases-list.html) · [Android Studio / ferramentas de linha de comando](https://developer.android.com/studio)
- [Android CLI](https://d.android.com/tools/agents/android-cli)

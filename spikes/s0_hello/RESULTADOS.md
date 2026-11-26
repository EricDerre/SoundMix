# Spike S0 — Ambiente e "olá mundo" (Windows + Android)

**Data:** 26/11/2026 · **Status:** ✅ validado no Windows, no emulador e no celular real

Projeto: app padrão do `flutter create` (`dev.soundmix.spike.s0_hello`).

## Windows

| Item | Resultado |
|---|---|
| Toolchain | Flutter 3.50.1 + VS 2026 Build Tools 18.5 (Windows SDK 10.0.26100) |
| Build release | ✅ 86 s no primeiro build (inclui baixar os artefatos do engine) |
| Execução | ✅ janela "s0_hello" em 0,8 s, ~94 MB de RAM, fecha normalmente (código 0) |
| Tamanho | `s0_hello.exe` 88 KB + `flutter_windows.dll` ~20 MB |

## Android

| Item | Resultado |
|---|---|
| Toolchain | Android SDK (platform 36, build-tools 36.1.0; o AGP baixou sozinho o 36.0.0), NDK 28.2, Gradle 9.5.0, JDK 25 (JBR do Android Studio) |
| Build debug | ✅ 129 s no primeiro build (depois da correção abaixo) |
| APK debug | 150,7 MB (normal em debug: todas as arquiteturas + JIT; o release será bem menor) |
| Emulador | ✅ WHPX ativo; AVD Android 16 x86_64 inicia em ~76 s sem janela |
| Execução | ✅ instalou e abriu (`TotalTime` 7,5 s em debug); 3 toques no "+" → contador 3 |

## Problemas encontrados e correções

| Problema | Causa | Correção |
|---|---|---|
| SDK "sumiu" fora do Claude | O app Claude é MSIX: pastas novas no AppData vão para a área privada dele | SDK em `%USERPROFILE%\develop\android-sdk`; `tools/setup-user-env.ps1` para o uso fora do Claude |
| `sdkmanager --licenses` não aceitou | O PowerShell não repassa as respostas por pipe para o `.bat` | Git Bash com `yes \|` |
| Gradle: `Unable to establish loopback connection` (`Invalid argument: connect`) | O Java não cria sockets AF_UNIX na pasta temporária virtualizada | `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=%USERPROFILE%\develop\tmp` (no `dev-env`) |

## Celular real — POCO X5 5G (HyperOS 1.0, Android 14), 26/11/2026

- ✅ Instalou via ADB depois de ligar "Instalar via USB" (exige toque em "Instalar" no celular a cada instalação).
- ✅ Abriu em 9,5 s (build de debug) e respondeu a toques simulados (exige "Depuração USB (configurações de segurança)").

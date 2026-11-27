# Spike S7 — Tela de bloqueio própria (Android)

**Datas:** 26–27/11/2026 · **Status:** ✅ validado no emulador Android 16 e no celular (HyperOS 1.0 / Android 14)

> **Decisão de 27/11/2026 (depois do spike):** o visualizador fica **só dentro do app**. A tela de bloqueio usa os **controles de mídia do sistema**, que não pedem permissão. A tela própria funciona, mas fica como opção futura, documentada aqui e no [ADR 0005](../../docs/adr/0005-tela-de-bloqueio.md).

## O que o spike testa

Com música tocando e o SoundMix em segundo plano, quando a tela apaga:

1. **Abrir a tela do SoundMix por cima do bloqueio** (`showWhenLocked`), por dois caminhos:
   - **Sobreposição:** `startActivity` ao apagar a tela. Exige uma isenção da regra "app em segundo plano não abre telas": a permissão "Aparecer sobre outros apps" (`SYSTEM_ALERT_WINDOW`).
   - **Tela cheia:** notificação com `setFullScreenIntent`, a mesma dos alarmes. Quem abre a tela é o sistema.
2. **Duas interfaces:** nativa (Kotlin, barras sintéticas) e **Flutter**. A versão Flutter roda numa segunda engine derivada da engine do player (mesmo `FlutterEngineGroup`) e recebe a FFT real pelo `IsolateNameServer`.
3. **Saída:** o botão "Desbloquear" (`requestDismissKeyguard`) e o fechamento automático quando a pessoa desbloqueia pelo sistema (digital/PIN).

## App de teste

- `lib/main.dart`
  - `main()`: player `mpv_audio_kit` em loop, com volume 10% (quase inaudível) e FFT de 32 bandas a cada 16 ms.
  - "relay" da FFT: só liga enquanto alguma tela estiver inscrita.
  - `lockMain()`: a tela de bloqueio em Flutter.
- `android/.../S7.kt`
  - `LockController`: recebe os avisos de tela apagada e acesa, abre a tela ou posta a notificação, mede os tempos e fecha a tela quando o celular é desbloqueado.
  - `S7Engines`: o grupo de engines e a engine da tela de bloqueio, pré-aquecida.
  - `S7Log`: o registro.
- `NativeLockActivity.kt` e `FlutterLockActivity.kt`: as telas.
  - Cada uma em tarefa própria e fora dos Recentes: ao sair, a pessoa volta ao app em que estava.
- `tool/run_case.sh`: roteiro pelo adb.
  - Etapas: abre o app → tela inicial → apaga → acende → registra foco, estado do bloqueio, memória, `s7.log` e logcat filtrado.
  - Só tira captura quando a tela do S7 está em foco: a do sistema pode ter notificações pessoais.
  - Com bloqueio seguro, espera a pessoa desbloquear entre os cenários.

```bash
S7_OUT=<pasta> tool/run_case.sh <nome> <modo> <ui> <saw> <m10020> <m10021> <fsi> [...]
# modo: overlay | overlay_on | fsi | fsi_on    ui: native | flutter
```

## Resultados — emulador Android 16 (API 36, x86_64, bloqueio de deslizar)

| Cenário | Caminho | Permissão | Resultado |
|---|---|---|---|
| E-A | sobreposição ao apagar | nenhuma | ❌ o Android bloqueia: `startActivity` não dá erro, mas nada abre |
| E-B / E-B2 | sobreposição ao apagar | "Aparecer sobre outros apps" | ✅ abre 46–59 ms depois de apagar, por cima do bloqueio (`occluded=true`). Ao acender, já está lá; 60 quadros/s |
| E-C | tela cheia **ao apagar** | nenhuma | ⚠️ abre, mas **o sistema acende a tela** 0,3 s depois. **Inviável:** a pessoa não conseguiria deixar a tela apagada |
| E-D | tela cheia **ao acender** | nenhuma | ✅ abre 0,32 s depois de acender (a tela do sistema aparece por um instante) |
| E-F | sobreposição ao apagar, **tela Flutter** | "Aparecer sobre outros apps" | ✅ engine pré-aquecida em 23–47 ms; tela aberta em 65 ms; 1º quadro 28–35 ms depois de acender; FFT 51–61/s; 49–55 quadros/s |

- No Android 16, a notificação de tela cheia veio liberada por padrão (`canUseFullScreenIntent() = true`) para o app instalado pelo adb.

## Resultados — celular (POCO X5 5G, HyperOS 1.0 / Android 14, bloqueio com PIN/digital)

**Estado logo depois de instalar pelo USB:** o HyperOS nega as quatro permissões que importam aqui.
- `SYSTEM_ALERT_WINDOW` ("Aparecer sobre outros apps"): `ignore`.
- `MIUIOP(10020)` ("Mostrar na tela de bloqueio"): `ignore`.
- `MIUIOP(10021)` ("Abrir novas janelas em segundo plano"): `ignore`.
- `USE_FULL_SCREEN_INTENT` (notificação de tela cheia): `ignore`. No Android puro, ela vem liberada.

| Cenário | Caminho | Sobre outros apps | 10020 bloqueio | 10021 2º plano | Tela cheia | Resultado |
|---|---|---|---|---|---|---|
| P-A | sobreposição | ✗ | ✗ | ✗ | — | ❌ `Background activity launch blocked` (Android) |
| P-B4 | sobreposição | ✗ | ✓ | ✓ | — | ❌ bloqueado pelo Android: as permissões da Xiaomi não substituem a "Sobre outros apps" |
| P-B1 | sobreposição | ✓ | ✗ | ✗ | — | ❌ o Android libera, o HyperOS bloqueia |
| P-B2 | sobreposição | ✓ | ✗ | ✓ | — | ❌ `MIUILOG- Permission Denied Activity KeyguardLocked` |
| P-B5 | sobreposição | ✓ | ✓ | ✗ | — | ❌ `MIUILOG- Permission Denied Activity` (abertura a partir do 2º plano) |
| **P-B3** | sobreposição | ✓ | ✓ | ✓ | — | ✅ abre 0,12 s depois de apagar; ao acender, já está por cima do bloqueio |
| P-C2 | tela cheia ao acender | ✗ | ✗ | ✗ | ✓ | ⚠️ o sistema abre a tela 0,38 s depois de acender, mas o HyperOS a esconde atrás do bloqueio (`Show when locked PermissionDenied`) |
| **P-C3** | tela cheia ao acender | ✗ | ✓ | ✗ | ✓ | ✅ por cima do bloqueio 0,39 s depois de acender; "Desbloquear" pediu a digital/PIN e funcionou |
| **P-D** | sobreposição, **tela Flutter** | ✓ | ✓ | ✓ | — | ✅ engine derivada em 5 ms; tela aberta 0,11 s depois de apagar; 1º quadro 79 ms depois de acender; **58–61 quadros/s**, FFT 61–63/s |

**Conclusão no HyperOS:** o caminho da sobreposição precisa de **3 permissões**. O da tela cheia (só ao acender) precisa de **2**: "notificações de tela cheia" e "Mostrar na tela de bloqueio".

**Outros resultados**
- **Memória (PSS do app com o player):**
  - ~87–113 MB sem a tela de bloqueio;
  - 141–154 MB com a tela nativa aberta;
  - 196 MB com a tela Flutter aberta. A diferença é sobretudo de buffers gráficos e só existe enquanto a tela está visível.
- **Aviso `USER_PRESENT`:**
  - No HyperOS (Android 14), chegou na hora do desbloqueio.
  - No emulador Android 16, ficou parado minutos na fila de avisos de segundo plano (`dumpsys activity broadcasts`).
- **Fechar a tela sozinha:**
  - O que funcionou nos dois: conferir `isKeyguardLocked` a cada 300 ms enquanto a tela está visível. Ela fecha em até 0,3 s depois do desbloqueio.
  - Não fechar pela chegada do `USER_PRESENT`: um aviso atrasado fecharia uma tela de bloqueio nova por engano.
- **Ler as permissões da Xiaomi:**
  - O app consegue lê-las por reflexão: `AppOpsManager.checkOpNoThrow(int, int, String)` com os códigos 10020 e 10021.
  - O editor de permissões da Xiaomi abre pela intent `miui.intent.action.APP_PERM_EDITOR` (`com.miui.securitycenter`).

## Conclusões

1. **Tecnicamente viável** no Android puro e no HyperOS, inclusive com interface em Flutter e FFT real a 60 quadros/s.
2. **Sobreposição é o caminho sem atraso.** A tela fica pronta antes de acender. O custo é de permissões:
   - Android puro: 1 ("Aparecer sobre outros apps"). No Android 15+, em app instalado por APK, ela vira "configuração restrita": antes de ligá-la, a pessoa toca em ⋮ → "Permitir configurações restritas" ([fonte](https://intercom.help/deploygate/en/articles/10319085-what-should-i-do-when-allow-display-over-other-apps-is-disabled-for-android-15-devices); não testado aqui).
   - Xiaomi: 3.
3. **A notificação de tela cheia só serve ao acender a tela.** Disparada ao apagar, ela acende a tela de novo. Ao acender, há ~0,3–0,4 s de atraso.
   - Android puro: sem configuração.
   - Xiaomi: 2 permissões.
4. Sem nenhuma permissão, nada abre. O app precisaria guiar a pessoa por 1 a 3 telas de ajuste, conforme o aparelho.
5. **Por isso, a decisão de 27/11/2026:** o visualizador fica só no app, e o bloqueio usa os controles de mídia do sistema, sem permissões. Se a tela própria voltar a ser desejada, o caminho está mapeado no [ADR 0005](../../docs/adr/0005-tela-de-bloqueio.md).

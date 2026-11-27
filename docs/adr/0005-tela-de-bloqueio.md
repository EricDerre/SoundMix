# ADR 0005 — Tela de bloqueio: controles de mídia do sistema (tela própria fica como opção)

- **Status:** aceito
- **Data:** 27/11/2026
- **Validação:** [spike S7](../../spikes/s7_lockscreen/RESULTADOS.md) (emulador Android 16; POCO X5 5G, HyperOS 1.0/Android 14)

## Contexto

O pedido original incluía um visualizador na tela de bloqueio e na "barra de tarefas do celular". Em 26/11/2026:
- A "barra" virou a notificação de mídia. O Android 13+ desenha esses controles e não deixa animar.
- O bloqueio virou uma **tela própria** do SoundMix por cima do bloqueio, para levar o visualizador para lá.

O Android só deixa um app em segundo plano abrir telas com uma exceção: a permissão "Aparecer sobre outros apps" ou uma notificação de tela cheia. O HyperOS ainda acrescenta permissões próprias.

O S7 mostrou que a tela própria funciona, inclusive em Flutter, com a FFT real a 60 quadros/s. O custo em permissões é este:

| Aparelho | Caminho sem atraso (abre ao apagar a tela) | Caminho pela notificação de tela cheia (abre ao acender, com ~0,3–0,4 s de atraso) |
|---|---|---|
| Android puro 14–16 | 1: "Aparecer sobre outros apps". No 15+, em app instalado por APK, antes é preciso "Permitir configurações restritas" | nenhuma: vem liberada fora da Play Store |
| Xiaomi (HyperOS 1.0) | 3: "Aparecer sobre outros apps", "Mostrar na tela de bloqueio" e "Abrir novas janelas em segundo plano" | 2: "Notificações em tela cheia" e "Mostrar na tela de bloqueio" |

Em 27/11/2026, com esses resultados, o usuário decidiu que **o visualizador fica só no app**.

## Decisão

1. **Visualizador animado só dentro do app.**
2. **Tela de bloqueio, notificação e configurações rápidas: o player de mídia do sistema.** Ele é alimentado pela sessão de mídia do `mpv_audio_kit` (`setMediaSession`) e mostra:
   - capa, título e artista;
   - play/pausa, anterior e próxima;
   - barra de progresso e botões extras.

   Não exige nenhuma permissão além das de reprodução e notificação.
3. **A tela de bloqueio própria fica como opção futura, sem implementação.** Se voltar, seguir o que o S7 validou:
   - **Tela:** `Activity` com `showWhenLocked`, em tarefa própria e fora dos Recentes. Ao sair, a pessoa volta ao app anterior.
   - **Interface:** Flutter, numa segunda engine derivada do mesmo `FlutterEngineGroup`, pré-aquecida quando a música começa. Os dados do player chegam pelo `IsolateNameServer`.
   - **Quando abrir:**
     - ao **apagar** a tela, com "Aparecer sobre outros apps" (+ 10020/10021 na Xiaomi);
     - sem essa permissão, com a notificação de tela cheia ao **acender**. Nunca ao apagar: ela acende a tela de novo.
   - **Saída:**
     - botão com `requestDismissKeyguard`;
     - fechamento automático conferindo `isKeyguardLocked` a cada 300 ms enquanto a tela está visível. O `USER_PRESENT` não serve: chegou com minutos de atraso no Android 16.
   - **Guia de permissões:**
     - ler o estado com `Settings.canDrawOverlays`, `NotificationManager.canUseFullScreenIntent` e `AppOpsManager.checkOpNoThrow` (10020/10021, por reflexão);
     - abrir o editor da Xiaomi pela intent `miui.intent.action.APP_PERM_EDITOR`.

## Alternativas descartadas

- **Tela própria por padrão:** exigiria guiar a pessoa por 1 a 3 telas de ajuste e custaria de +40 a +95 MB de memória enquanto aberta. Fica como opção futura (item 3).
- **Papel de parede animado e sobreposição na borda:** levantadas na pesquisa ([03](../pesquisa/03-player-audio.md)). Com o visualizador só no app, deixam de ser necessárias.

## Consequências

- (+) Nenhuma permissão extra e nenhuma tela de ajuste; o comportamento é igual em qualquer fabricante.
- (+) Menos código nativo, e nada de memória extra fora do app.
- (+) Os controles no bloqueio já funcionam pela sessão de mídia, validada no S3.
- (−) Sem visualizador e sem visual próprio fora do app: o bloqueio tem o visual do sistema (Android/HyperOS).
- (=) O spike `spikes/s7_lockscreen` fica no repositório como referência.

# 08 — Ferramentas de desenvolvimento (plugins, MCP e skills)

## Instalar (recomendado)

| Ferramenta | O que traz | Como |
|---|---|---|
| Plugin **Dart and Flutter** (oficial do time do Flutter, no diretório da Anthropic) | Servidor MCP do Dart (análise, correções, testes, hot reload, árvore de widgets, busca no pub.dev; requer Dart 3.9+) + skills: FFI/`ffigen`, assets nativos, testes unitários/de widget/de integração, layout responsivo, arquitetura, rotas, localização | Card de instalação, ou `claude plugin marketplace add flutter/agent-plugins` e `claude plugin install dart-flutter@dart-flutter` |
| **mobile-mcp** (mobile-next) | Controla celular ou emulador Android: screenshots, toques, árvore de interface, logcat | `claude mcp add mobile-mcp -- npx -y @mobilenext/mobile-mcp@latest` (requer `adb` no PATH) |

Alternativa ao mobile-mcp no diretório: o plugin **Android Emulator QA** (comunidade), que abre o app, inspeciona a interface e coleta screenshots e logs do emulador.

## Opcionais (avaliar depois)

- **Very Good AI Flutter Plugin** (Very Good Ventures): skills de arquitetura em camadas, testes, **conformidade de licenças** (útil com tantas licenças diferentes) e um ciclo "green-gate" (analyze/format/test até passar), com hooks automáticos. Sobrepõe parte do plugin oficial.
- **Flutter Skills** (comunidade): Riverpod 3, drift, canvas customizado, performance.

## Já disponível nesta sessão

- **Hugging Face MCP** (conta conectada): achar e baixar modelos (Demucs, Beat This!, Basic Pitch).
- **Navegador embutido:** docs, pub.dev, GitHub.
- **Computer use:** testar visualmente o app no Windows.
- **Desktop Commander:** processos longos (builds, emulador).
- **Skills úteis:** `mattpocock-skills:prototype` (spikes), `:tdd`, `:domain-modeling`, `:codebase-design`, `:grilling` (refinar requisitos), `engineering:architecture` (ADRs), `engineering:testing-strategy`, `design:design-system`, `design:accessibility-review`, `code-review`, `security-review` (servidor de sincronização), `run`, `anthropic-skills:skill-creator` (criar uma skill "soundmix-dev" com os comandos e armadilhas do projeto, como a do ProjetoTeste).

## Não recomendados

- AudioPod (separação de stems na nuvem, serviço pago), Bitrise e BrowserStack (pagos), plugins de Web Audio.
- O MCP do GitHub falhou na conexão (autenticação incompatível). Usamos o **GitHub CLI 2.106.0** (portátil, em `%USERPROFILE%\develop\tools\gh`, login feito em 26/11/2026).

## Fontes

- [Dart and Flutter MCP server](https://docs.flutter.dev/ai/mcp-server) · [mobile-mcp](https://github.com/mobile-next/mobile-mcp)

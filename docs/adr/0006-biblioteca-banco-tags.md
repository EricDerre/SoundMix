# ADR 0006 — Biblioteca: banco, estado e leitura de tags

- **Status:** aceito
- **Data:** 27/11/2026
- **Validação:** [spike S8](../../spikes/s8_library/RESULTADOS.md) (Windows: Ryzen 7 5800H · Android: POCO X5 5G, HyperOS 1.0/Android 14, com a biblioteca real do celular)

## Contexto

O player da Fase 1 precisa de uma biblioteca local com milhares de faixas, no Android e no Windows:
- listas grandes que rolam lisas;
- busca enquanto digita, em português, ignorando acentos;
- álbuns, artistas e pastas;
- varredura incremental.

O CLAUDE.md deixava o `drift` e o Riverpod "a validar". Também faltava escolher como ler as tags nas duas plataformas. As regras continuam as mesmas: tudo grátis, licenças compatíveis com a GPL-3.0 e nenhum serviço externo.

## Decisão

1. **Banco: `drift` 2.35 (MIT).**
   - Usa o SQLite que o pacote `sqlite3` 3.x empacota: domínio público, a mesma versão (3.54, com FTS5) nas duas plataformas.
   - O `drift_flutter` abre o banco num isolate próprio, em modo WAL.
   - O esquema fica em arquivos `.drift` (SQL puro), com as migrações do drift.
2. **Busca: FTS5.**
   - Índice com conteúdo externo (`content='tracks'`), que não duplica o texto, mantido por gatilhos.
   - Tokenizador `unicode61 remove_diacritics 2`: ignora acentos e maiúsculas.
   - Cada palavra digitada vira um prefixo.
3. **Ordenação** por uma chave calculada no Dart: minúsculas, sem acentos e sem pontuação no começo. O `NOCASE` do SQLite só entende A–Z.
4. **Estado: Riverpod 3 (MIT), sem geração de código** (`Provider`, `StreamProvider`, `NotifierProvider`). O `build_runner` fica só para o drift.
5. **Tags: `audio_metadata_reader` (MIT, Dart puro).**
   - Fica atrás de uma interface própria (`TagReader`), para poder trocar de leitor.
   - Usa o `readAllMetadata`, com o mapeamento de cada formato feito por nós.
   - Lê em 4 isolates.
6. **Arquivo com tag ilegível entra na biblioteca assim mesmo.**
   - O título vira o nome do arquivo. No Android, título, artista, álbum e duração do MediaStore servem de reserva.
   - A faixa fica marcada para ser lida de novo quando o leitor for corrigido.
   - Se a duração faltar, vale a do MediaStore no Android; no Windows, a que o mpv informa ao tocar.
7. **Descoberta das músicas.**
   - **Android:** pelo MediaStore, com um canal próprio em Kotlin que devolve colunas em listas paralelas: caminho, tamanho, data, duração e tipo.
   - **Windows:** pelas pastas escolhidas, com a pasta Música como padrão.
   - A varredura é incremental: só lê as tags de arquivos novos ou alterados, comparando caminho, tamanho e data de modificação.
   - A primeira varredura roda em segundo plano e grava em lotes, mostrando o progresso.
8. **Listas** com `ListView.builder`, altura fixa por linha e uma linha própria e leve, sem `ListTile`.
   - No celular, com toques de verdade, o `ListTile` custou ~16 ms por quadro só para desenhar: 395 de 1.032 quadros passaram do limite de 60 Hz.
   - A linha leve, com o mesmo conteúdo, custou 2,5 ms e não teve nenhum quadro acima do limite.
   - Desempenho de rolagem no Android se mede com toques de verdade (`adb shell input swipe`). A rolagem automática não dispara a aceleração do processador e sai 4–6× mais lenta.
9. **Correções no leitor de tags.**
   - Problemas: o `int.parse` nos números das tags Vorbis, o `aART` do M4A que ele não lê e o TPE2 no `readMetadata`.
   - Até sair uma versão corrigida, valem a reserva do item 6 ou uma cópia corrigida no repositório, que a licença MIT permite.
   - Propor as correções ao autor depende do OK do usuário, porque sai pela conta dele no GitHub.
10. **Editor de tags (fase futura):** o gravador do pacote não grava Opus nem WebM, nem o nº do disco e a letra. Fica para avaliar quando chegarmos lá.

## Consequências

- (+) **Banco rápido nas duas plataformas.** Com 20 mil faixas, no celular:
  - inserir tudo leva 1,8 s e carregar a lista inteira 0,4 s;
  - a lista de álbuns sai em 32 ms;
  - a busca sem acento leva até 14 ms (no PC, até 3 ms).
- (+) **Mesmo SQLite e mesmas consultas** no Android e no Windows, o que ajuda na sincronização da Fase 5.
- (+) **A lista do MediaStore é instantânea:** 402 arquivos em 33 ms.
- (+) **Tags sem código nativo:** o leitor é Dart puro, e com 4 isolates e o cache quente o celular lê 2,6 ms por arquivo.
- (−) **A primeira varredura no celular é lenta com o cache frio:** ~31 ms por arquivo num isolate (12,6 s para 402). Uma biblioteca de 5 mil faixas pode levar alguns minutos na primeira vez. Por isso a varredura roda em segundo plano, em lotes e com progresso, e depois é incremental.
- (−) **O leitor de tags falha** em 2,2% dos arquivos reais e não lê o artista do álbum no M4A. Também deixou 25 M4A sem duração (77 dos 235 M4A do celular são fragmentados). Daí as reservas dos itens 6 e 9.
- (−) **O leitor tem um único mantenedor.** A interface `TagReader` permite trocar de leitor sem mexer no resto, por exemplo pelo lofty, em Rust, via FFI.
- (−) **O build baixa coisas sozinho:**
  - o pacote `sqlite3` baixa o SQLite pré-compilado do GitHub e confere o sha256;
  - o `path_provider_android` traz o plugin `jni`, que fez o Gradle instalar o CMake 3.22.1 no SDK.
- (−) **Alguns `.webm` ficam de fora no Android:** o MediaStore os classifica como vídeo. Ler esses arquivos exigiria `READ_MEDIA_VIDEO`. O nosso downloader já grava `.opus`.
- Fica para a Fase 1: pedir 120 Hz no Android (o app ficou a 60 Hz), medir a varredura fria com 4 isolates e achar a causa das 2 falhas em M4A.

// SPDX-License-Identifier: GPL-3.0-or-later
// O app inteiro na tela, com banco em memória, motor de áudio de mentira e
// uma biblioteca falsa: procurar músicas, tocar uma e pausar pelo mini-player.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundmix/app/app.dart';
import 'package:soundmix/core/audio/audio_engine.dart';
import 'package:soundmix/core/library/cover_store.dart';
import 'package:soundmix/core/library/models.dart';
import 'package:soundmix/core/playback/leveler.dart';
import 'package:soundmix/core/playback/queue_player.dart';
import 'package:soundmix/core/providers.dart';
import 'package:soundmix/features/library/library_providers.dart';

import 'fakes.dart';

void main() {
  testWidgets('procurar, tocar e pausar', (tester) async {
    final db = memoryDatabase();
    final engine = FakeAudioEngine();
    final reader = FakeTagReader()
      ..tags['/m/a.opus'] = (TrackTags()
        ..title = 'Alvorada'
        ..artist = 'Cartola'
        ..album = 'Verde que te quero rosa');
    final source = FakeSource([SourceFile(path: '/m/a.opus', size: 1, modifiedMs: 1)]);
    final covers = Directory.systemTemp.createTempSync('soundmix_app_test_');
    addTearDown(() => covers.deleteSync(recursive: true));
    final coverStore = CoverStore(db: db, extractor: FakeCoverExtractor(), directory: () async => covers);

    // A fila roda no relógio de mentira do teste, como o resto da tela. O drift
    // usa timers por dentro, então em vez de esperar com await, o teste avança
    // o relógio (pump) até a fila ficar pronta.
    final queue = QueuePlayer(engine: engine, db: db);
    final leveler = Leveler(
        engine: engine, db: db, analyzer: FakeLoudnessAnalyzer(), queue: queue, libraryAllowed: () => false);
    var ready = false;
    unawaited(queue.init().then((_) => leveler.init()).then((_) => ready = true));

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        audioEngineProvider.overrideWithValue(engine),
        queuePlayerProvider.overrideWithValue(queue),
        levelerProvider.overrideWithValue(leveler),
        librarySourceProvider.overrideWithValue(source),
        tagReaderProvider.overrideWithValue(reader),
        coverStoreProvider.overrideWithValue(coverStore),
        coverDirPathProvider.overrideWith((ref) async => covers.path),
      ],
      child: const SoundMixApp(),
    ));
    for (var i = 0; i < 50 && !ready; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(ready, isTrue, reason: 'a fila ficou pronta');

    // Ao abrir, a biblioteca é procurada sozinha (no Windows não há permissão a pedir).
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    await _settle(tester);
    expect(find.text('Biblioteca'), findsWidgets);
    expect(find.text('Alvorada'), findsOneWidget);

    await tester.tap(find.text('Alvorada'));
    await _settle(tester);
    expect(engine.playlist, [EngineTrack.uriOf('/m/a.opus')]);
    expect(find.byTooltip('Pausar'), findsOneWidget);

    await tester.tap(find.byTooltip('Pausar'));
    await _settle(tester);
    expect(engine.state.playing, isFalse);
    expect(find.byTooltip('Tocar'), findsOneWidget);

    // Mini-player → tela do player → fila.
    await tester.tap(find.text('Cartola').last);
    await _settle(tester);
    expect(find.byTooltip('Repetir: desligado'), findsOneWidget);
    await tester.tap(find.byTooltip('Repetir: desligado'));
    await _settle(tester);
    expect(find.byTooltip('Repetir: a fila'), findsOneWidget);
    await tester.tap(find.byTooltip('Fila'));
    await _settle(tester);
    expect(find.text('Fila · 1 música'), findsOneWidget);
    await tester.pageBack();
    await _settle(tester);
    await tester.tap(find.byTooltip('Fechar'));
    await _settle(tester);

    // A aba Fila na barra de baixo e os Ajustes na engrenagem do topo.
    await tester.tap(find.text('Fila'));
    await _settle(tester);
    expect(find.text('Fila · 1 música'), findsOneWidget);
    await tester.tap(find.byTooltip('Ajustes').first);
    await _settle(tester);
    expect(find.text('Aparência'), findsOneWidget);
    // Nivelar volume: por faixa por padrão; a escolha vai para o nivelador.
    expect(find.text('Nivelar volume'), findsOneWidget);
    expect(leveler.mode, LevelingMode.track);
    await tester.tap(find.text('Por álbum'));
    await _settle(tester);
    expect(leveler.mode, LevelingMode.album);
    await tester.pageBack();
    await _settle(tester);
    await tester.tap(find.text('Biblioteca'));
    await _settle(tester);

    // Aba Álbuns e busca sem acento.
    await tester.tap(find.text('Álbuns'));
    await _settle(tester);
    expect(find.text('Verde que te quero rosa'), findsOneWidget);
    await tester.tap(find.byTooltip('Buscar'));
    await _settle(tester);
    await tester.enterText(find.byType(TextField), 'CARTOLA');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await _settle(tester);
    expect(find.text('Artistas'), findsOneWidget);
    expect(find.text('Alvorada'), findsOneWidget);

    // Fecha tudo antes do fim do teste. O drift usa timers nas consultas
    // reativas, e fechar o banco dentro do relógio de mentira do teste trava:
    // por isso o close roda em tempo real (runAsync).
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    unawaited(leveler.dispose());
    unawaited(queue.dispose()); // cancela o timer que salva o ponto
    await tester.pump(const Duration(milliseconds: 10));
    await tester.runAsync(db.close);
  });
}

/// pumpAndSettle com limite curto: uma animação sem fim falha em segundos, não em 10 minutos.
Future<void> _settle(WidgetTester tester) =>
    tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 5));

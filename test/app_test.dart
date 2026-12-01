// SPDX-License-Identifier: GPL-3.0-or-later
// O app inteiro na tela, com banco em memória, motor de áudio de mentira e
// uma biblioteca falsa: procurar músicas, tocar uma e pausar pelo mini-player.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soundmix/app/app.dart';
import 'package:soundmix/core/library/cover_store.dart';
import 'package:soundmix/core/library/models.dart';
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

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        audioEngineProvider.overrideWithValue(engine),
        librarySourceProvider.overrideWithValue(source),
        tagReaderProvider.overrideWithValue(reader),
        coverStoreProvider.overrideWithValue(coverStore),
        coverDirPathProvider.overrideWith((ref) async => covers.path),
      ],
      child: const SoundMixApp(),
    ));

    // Ao abrir, a biblioteca é procurada sozinha (no Windows não há permissão a pedir).
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pump();
    await _settle(tester);
    expect(find.text('Biblioteca'), findsWidgets);
    expect(find.text('Alvorada'), findsOneWidget);

    await tester.tap(find.text('Alvorada'));
    await _settle(tester);
    expect(engine.opened.single.single.path, '/m/a.opus');
    expect(find.byTooltip('Pausar'), findsOneWidget);

    await tester.tap(find.byTooltip('Pausar'));
    await _settle(tester);
    expect(engine.state.playing, isFalse);
    expect(find.byTooltip('Tocar'), findsOneWidget);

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
    await tester.runAsync(db.close);
  });
}

/// pumpAndSettle com limite curto: uma animação sem fim falha em segundos, não em 10 minutos.
Future<void> _settle(WidgetTester tester) =>
    tester.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 5));

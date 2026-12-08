// SPDX-License-Identifier: GPL-3.0-or-later
// O app de verdade no Windows: mpv, banco em arquivo e tags dos arquivos de
// teste dos spikes (pasta SOUNDMIX_TEST_MEDIA ou develop\tmp\s3-media).
//   flutter test integration_test -d windows
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';
import 'package:soundmix/app/app.dart';
import 'package:soundmix/app/home_shell.dart';
import 'package:soundmix/core/audio/audio_engine.dart';
import 'package:soundmix/core/audio/mpv_audio_engine.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/library/cover_extractor.dart';
import 'package:soundmix/core/library/cover_store.dart';
import 'package:soundmix/core/library/folder_source.dart';
import 'package:soundmix/core/playback/queue_player.dart';
import 'package:soundmix/core/providers.dart';
import 'package:soundmix/features/library/library_providers.dart';
import 'package:soundmix/features/library/library_tabs.dart';
import 'package:soundmix/features/library/track_row.dart';

String get _media =>
    Platform.environment['SOUNDMIX_TEST_MEDIA'] ??
    '${Platform.environment['USERPROFILE']}\\develop\\tmp\\s3-media';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('varre a pasta de teste e toca a primeira música', (tester) async {
    if (!Directory(_media).existsSync()) {
      markTestSkipped('sem a pasta de mídia de teste: $_media');
      return;
    }
    MpvAudioKit.ensureInitialized();
    final dbFile = File('${Directory.systemTemp.path}\\soundmix_it_${DateTime.now().millisecondsSinceEpoch}.sqlite');
    final db = AppDatabase(NativeDatabase.createInBackground(dbFile));
    final engine = await MpvAudioEngine.create(audioDriver: 'null');
    final queue = QueuePlayer(engine: engine, db: db);
    await queue.init();
    final covers = Directory(
        '${Directory.systemTemp.path}${Platform.pathSeparator}soundmix_it_covers_${DateTime.now().millisecondsSinceEpoch}');
    final coverStore = CoverStore(db: db, extractor: DartCoverExtractor(folderImages: true), directory: () async => covers);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        audioEngineProvider.overrideWithValue(engine),
        queuePlayerProvider.overrideWithValue(queue),
        librarySourceProvider.overrideWithValue(FolderSource(() async => [_media])),
        coverStoreProvider.overrideWithValue(coverStore),
        coverDirPathProvider.overrideWith((ref) async => covers.path),
      ],
      child: const SoundMixApp(),
    ));

    // A varredura começa sozinha; espera ela terminar e as faixas aparecerem.
    final container = ProviderScope.containerOf(tester.element(find.byType(HomeShell)));
    await _waitFor(
      tester,
      () => switch (container.read(scanControllerProvider)) { ScanIdle(last: _?) => true, _ => false },
      'fim da varredura',
    );
    await _waitFor(tester, () => find.byType(TrackRow).evaluate().isNotEmpty, 'faixas na lista');
    final tracks = await db.allTracks().get();
    expect(tracks, isNotEmpty);
    debugPrint('IT: ${tracks.length} faixas; primeira: ${tracks.first.title} (${tracks.first.format})');
    final coverFiles = await db.coverFiles().get();
    final albums = await db.albumList().get();
    debugPrint('IT: ${albums.length} álbuns, ${coverFiles.length} com capa');
    expect(coverFiles, isNotEmpty, reason: 'os .opus do álbum de teste têm capa embutida');
    for (final c in coverFiles) {
      expect(File(CoverStore.path(covers.path, c.file!, large: true)).existsSync(), isTrue);
    }

    await tester.tap(find.text(tracks.first.title).first);
    await _waitFor(tester, () => engine.state.playing, 'tocando');
    final start = await engine.position.first;
    await tester.pump(const Duration(seconds: 2));
    await Future<void>.delayed(const Duration(seconds: 2));
    final later = await engine.position.first;
    debugPrint('IT: posição $start → $later, duração ${engine.state.duration}');
    expect(later, greaterThan(start));

    // O fim natural da faixa anda a fila, e a janela no mpv vira anterior/atual/próxima.
    await queue.settled();
    final before = queue.state.index;
    await engine.seek(engine.state.duration - const Duration(milliseconds: 800));
    await _waitFor(tester, () => queue.state.index == before + 1, 'avançar para a próxima faixa');
    await queue.settled();
    debugPrint('IT: fila ${before + 1}/${queue.state.items.length}; janela no mpv com ${engine.state.length} faixas');
    expect(engine.state.length, 3);
    expect(engine.state.currentUri, EngineTrack.uriOf(queue.state.current!.path));

    await tester.tap(find.byTooltip('Pausar'));
    await _waitFor(tester, () => !engine.state.playing, 'pausado');

    // A aba Álbuns mostra as capas da grade.
    await tester.tap(find.text('Álbuns'));
    await _waitFor(tester, () => find.byType(AlbumTile).evaluate().isNotEmpty, 'álbuns na grade');

    await tester.pumpWidget(const SizedBox());
    await queue.dispose();
    await engine.dispose();
    await db.close();
    dbFile.deleteSync();
    covers.deleteSync(recursive: true);
  });
}

Future<void> _waitFor(WidgetTester tester, bool Function() ok, String what) async {
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (ok()) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('esperei 20 s por: $what');
}

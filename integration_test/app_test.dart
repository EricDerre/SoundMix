// SPDX-License-Identifier: GPL-3.0-or-later
// O app de verdade no Windows: mpv, banco em arquivo e tags dos arquivos de
// teste dos spikes (pasta SOUNDMIX_TEST_MEDIA ou develop\tmp\s3-media).
//   flutter test integration_test -d windows
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';
import 'package:soundmix/app/app.dart';
import 'package:soundmix/app/home_shell.dart';
import 'package:soundmix/core/audio/audio_engine.dart';
import 'package:soundmix/core/audio/loudness.dart';
import 'package:soundmix/core/audio/mpv_audio_engine.dart';
import 'package:soundmix/core/audio/mpv_loudness_analyzer.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/library/cover_extractor.dart';
import 'package:soundmix/core/library/cover_store.dart';
import 'package:soundmix/core/library/folder_source.dart';
import 'package:soundmix/core/playback/leveler.dart';
import 'package:soundmix/core/playback/queue_player.dart';
import 'package:soundmix/core/providers.dart';
import 'package:soundmix/core/text/sort_key.dart';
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
    final analyzer = MpvLoudnessAnalyzer();
    final leveler = Leveler(engine: engine, db: db, analyzer: analyzer, queue: queue, libraryAllowed: () => false);
    await leveler.init();
    final covers = Directory(
        '${Directory.systemTemp.path}${Platform.pathSeparator}soundmix_it_covers_${DateTime.now().millisecondsSinceEpoch}');
    final coverStore = CoverStore(db: db, extractor: DartCoverExtractor(folderImages: true), directory: () async => covers);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        audioEngineProvider.overrideWithValue(engine),
        queuePlayerProvider.overrideWithValue(queue),
        levelerProvider.overrideWithValue(leveler),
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
    await leveler.dispose();
    await analyzer.dispose();
    await queue.dispose();
    await engine.dispose();
    await db.close();
    dbFile.deleteSync();
    covers.deleteSync(recursive: true);
  });

  testWidgets('mede a loudness dos arquivos e o nivelador ajusta o ganho do mpv', (tester) async {
    if (!Directory(_media).existsSync()) {
      markTestSkipped('sem a pasta de mídia de teste: $_media');
      return;
    }
    MpvAudioKit.ensureInitialized();
    final analyzer = MpvLoudnessAnalyzer();
    final files = Directory(_media).listSync(recursive: true).whereType<File>().map((f) => f.path).toList()..sort();
    final measures = <String, LoudnessMeasure?>{};
    for (final f in files) {
      final sw = Stopwatch()..start();
      final m = await analyzer.measure(f);
      measures[f.substring(_media.length + 1).replaceAll(r'\', '/')] = m;
      final size = File(f).lengthSync() / (1 << 20);
      debugPrint(
        'IT loudness: ${f.substring(_media.length + 1)} (${size.toStringAsFixed(1)} MB): '
        '${m == null ? 'sem medição' : '${m.integrated.toStringAsFixed(2)} LUFS, pico ${m.truePeak.toStringAsFixed(2)} dBTP'}'
        ' em ${sw.elapsedMilliseconds} ms',
      );
    }
    // A mesma música em formatos diferentes mede quase igual. O pico real só
    // bate entre os formatos sem perda: MP3, AAC e Opus o elevam um pouco.
    void sameSong(List<String> names, {List<String> lossless = const []}) {
      final ref = measures[names.first]!;
      for (final n in names.skip(1)) {
        final m = measures[n];
        expect(m, isNotNull, reason: n);
        expect(m!.integrated, closeTo(ref.integrated, 0.5), reason: '$n × ${names.first}');
      }
      for (final n in lossless) {
        expect(measures[n]!.truePeak, closeTo(ref.truePeak, 0.1), reason: '$n × ${names.first}');
      }
    }

    // O M4A não entra: é outra codificação do YouTube (itag 140), mais baixa.
    sameSong(['formats/fade.flac', 'formats/fade.mp3', 'formats/fade.opus']);
    // Referência independente: o filtro ebur128 do FFmpeg, medido em 08/12/2026
    // (LUFS e pico real com uma casa decimal).
    const ffmpeg = {
      'formats/fade.flac': (-6.9, 1.0),
      'formats/fade.m4a': (-7.8, 3.4),
      'formats/fade.mp3': (-6.9, 2.8),
      'album/01.opus': (-9.4, 2.3),
      'album/02.opus': (-6.8, null),
      'formats/invincible.webm': (-5.5, null),
      'gapless/full.wav': (-27.8, -27.1),
    };
    for (final MapEntry(key: name, value: (lufs, peak)) in ffmpeg.entries) {
      expect(measures[name]!.integrated, closeTo(lufs, 0.1), reason: '$name × FFmpeg');
      if (peak != null) expect(measures[name]!.truePeak, closeTo(peak, 0.1), reason: '$name × FFmpeg (pico)');
    }
    for (final part in ['part1', 'part2']) {
      sameSong(
        [
          for (final ext in ['wav', 'flac', 'm4a', 'mp3', 'opus']) 'gapless/$part.$ext',
        ],
        lossless: ['gapless/$part.flac'],
      );
    }
    // Arquivos diferentes não podem sair com o resultado do anterior.
    expect(
      measures['gapless/control_gap10ms.wav']!.integrated,
      isNot(closeTo(measures['formats/invincible.webm']!.integrated, 1)),
    );
    for (final e in measures.entries) {
      expect(e.value, isNotNull, reason: e.key);
      expect(e.value!.integrated, inInclusiveRange(-40, 0), reason: e.key);
      expect(e.value!.truePeak, inInclusiveRange(-40, 6), reason: e.key); // com perda, passa de 0 dBTP
    }

    // O nivelador de verdade: mede a faixa que começa a tocar e passa o ganho ao mpv.
    final dbFile = File('${Directory.systemTemp.path}\\soundmix_it_lv_${DateTime.now().millisecondsSinceEpoch}.sqlite');
    final db = AppDatabase(NativeDatabase.createInBackground(dbFile));
    final engine = await MpvAudioEngine.create(audioDriver: 'null');

    // O player principal abrindo arquivos durante as medições não muda nada. A
    // medição nativa do mpv_audio_kit, uma só por processo, saía com a loudness
    // do arquivo do player principal.
    var churning = true;
    final churn = () async {
      final others = ['album\\01.opus', 'album\\02.opus', 'formats\\fade.opus'];
      for (var i = 0; churning; i++) {
        await engine.open([EngineTrack(path: '$_media\\${others[i % others.length]}')], play: false);
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
    }();
    for (final name in ['formats/fade.flac', 'formats/fade.mp3', 'formats/invincible.webm']) {
      final m = await analyzer.measure('$_media\\${name.replaceAll('/', '\\')}');
      expect(m, isNotNull, reason: '$name com o player principal abrindo arquivos');
      expect(m!.integrated, closeTo(measures[name]!.integrated, 0.05), reason: '$name com o player principal abrindo arquivos');
      expect(m.truePeak, closeTo(measures[name]!.truePeak, 0.05), reason: '$name (pico)');
    }
    churning = false;
    await churn;
    await engine.stop();

    // Arquivo vazio ou que não é áudio (no celular havia downloads quebrados
    // de 0 bytes): falha rápido, sem medição.
    final junk = Directory.systemTemp.createTempSync('soundmix_it_junk');
    final empty = File('${junk.path}\\vazio.opus')..writeAsBytesSync(const []);
    final noise = File('${junk.path}\\lixo.m4a')..writeAsBytesSync([for (var i = 0; i < 200000; i++) (i * 7919) % 256]);
    for (final f in [empty, noise]) {
      final sw = Stopwatch()..start();
      expect(await analyzer.measure(f.path), isNull, reason: f.path);
      expect(sw.elapsed, lessThan(const Duration(seconds: 10)), reason: f.path);
    }
    junk.deleteSync(recursive: true);

    final queue = QueuePlayer(engine: engine, db: db);
    await queue.init();
    final leveler = Leveler(engine: engine, db: db, analyzer: analyzer, queue: queue, libraryAllowed: () => true);
    await leveler.init();
    final picks = [('album/01.opus', 'A'), ('album/02.opus', 'A'), ('formats/fade.mp3', 'B')];
    await db.upsertTracks([
      for (final (name, album) in picks)
        TracksCompanion.insert(
          path: '$_media\\${name.replaceAll('/', '\\')}',
          folder: _media,
          size: 1,
          modifiedMs: 1,
          addedMs: 1,
          format: name.split('.').last,
          title: name,
          album: Value(album),
          durationMs: const Value(1000),
          sortTitle: sortKey(name),
          sortArtist: '',
          sortAlbum: sortKey(album),
          albumKey: Value(albumKey(album: album, folder: _media)),
        ),
    ]);
    final tracks = await db.allTracks().get();
    tracks.sort((a, b) => a.id.compareTo(b.id));
    await queue.playList(tracks, start: 0);
    // O mpv devolve o ganho com 6 casas decimais.
    Future<bool> gainIs(double want) async => (((await engine.gainNow()) ?? double.nan) - want).abs() < 0.001;
    final first = levelingGain(
      loudness: measures['album/01.opus']!.integrated,
      truePeak: measures['album/01.opus']!.truePeak,
    );
    await _waitAsync(() => gainIs(first), 'ganho da faixa 1 no mpv ($first dB)');
    debugPrint('IT nivelador: faixa 1 → ${await engine.gainNow()} dB');

    await queue.next();
    final second = levelingGain(
      loudness: measures['album/02.opus']!.integrated,
      truePeak: measures['album/02.opus']!.truePeak,
    );
    await _waitAsync(() => gainIs(second), 'ganho da faixa 2 no mpv ($second dB)');
    debugPrint('IT nivelador: faixa 2 → ${await engine.gainNow()} dB');

    // Por álbum: as duas faixas do álbum A com o mesmo ganho.
    await _waitAsync(() async => await db.countToMeasure().getSingle() == 0, 'medir a biblioteca');
    await leveler.setMode(LevelingMode.album);
    final album = await leveler.gainFor(tracks[1]);
    expect(await leveler.gainFor(tracks[0]), album);
    await _waitAsync(() => gainIs(album), 'ganho do álbum no mpv ($album dB)');
    debugPrint('IT nivelador: álbum A → ${await engine.gainNow()} dB');

    await leveler.setMode(LevelingMode.off);
    await _waitAsync(() => gainIs(0), 'ganho 0 com o nivelador desligado');

    await leveler.dispose();
    await analyzer.dispose();
    await queue.dispose();
    await engine.dispose();
    await db.close();
    dbFile.deleteSync();
  });
}

Future<void> _waitAsync(Future<bool> Function() ok, String what) async {
  for (var i = 0; i < 300; i++) {
    if (await ok()) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('esperei 30 s por: $what');
}

Future<void> _waitFor(WidgetTester tester, bool Function() ok, String what) async {
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (ok()) return;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  fail('esperei 20 s por: $what');
}

// SPDX-License-Identifier: GPL-3.0-or-later
// Spike S8 — biblioteca e banco: tags em Dart puro, drift (SQLite + FTS5),
// Riverpod e, no Android, a lista do MediaStore.
//
// Sem --mode: abre a lista (gera faixas fictícias se o banco estiver vazio).
// Com --mode=tags|db|ui|touch|mediastore|all: mede, grava s8_<modo>.json em --out e fecha.
// Opções: --media=pasta1,pasta2  --n=20000  --workers=4  --db=arquivo  --all-library
//         --row=light (linha sem ListTile)  --seconds=20 (modo touch: só mede, o adb rola)
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'src/bench.dart';
import 'src/db.dart';
import 'src/synthetic.dart';
import 'src/tags.dart';
import 'src/ui.dart';

/// Pasta dentro de %USERPROFILE%\develop\tmp (fora do git).
String devTmp(String name) => '${Platform.environment['USERPROFILE'] ?? '.'}\\develop\\tmp\\$name';

class S8Options {
  S8Options(this.mode, this.out, this.media, this.n, this.workers, this.dbPath, this.allLibrary,
      this.lightRows, this.seconds);

  final String? mode;
  final String out;
  final List<String> media;
  final int n;
  final int workers;
  final String dbPath;
  final bool allLibrary;
  final bool lightRows;
  final int seconds;

  static Future<S8Options> parse(List<String> args) async {
    String? get(String k) {
      for (final a in args) {
        if (a.startsWith('--$k=')) return a.substring(k.length + 3);
      }
      return null;
    }

    final android = Platform.isAndroid;
    final out = get('out') ??
        (android ? '${(await getExternalStorageDirectory())!.path}/s8-out' : devTmp('s8-out'));
    final media = get('media')?.split(',') ??
        (android
            ? ['/storage/emulated/0/Music/SoundMixTest']
            : [devTmp('s3-media'), devTmp('s2-out'), devTmp('s4-media')]);
    final dbDir = android ? (await getApplicationSupportDirectory()).path : out;
    return S8Options(
      get('mode'),
      out,
      media,
      int.tryParse(get('n') ?? '') ?? 20000,
      int.tryParse(get('workers') ?? '') ?? max(1, min(4, Platform.numberOfProcessors - 1)),
      get('db') ?? '$dbDir${Platform.pathSeparator}library.sqlite',
      args.contains('--all-library'),
      get('row') == 'light',
      int.tryParse(get('seconds') ?? '') ?? 20,
    );
  }
}

Future<void> main(List<String> args) async {
  final appStart = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  final o = await S8Options.parse(args);
  Directory(o.out).createSync(recursive: true);

  final mode = o.mode;
  final name = '${mode ?? 'app'}${o.lightRows ? '_light' : ''}';
  final logSink = File('${o.out}/s8_$name.log').openWrite();
  void log(String m) {
    logSink.writeln('${DateTime.now().toIso8601String()} $m');
    debugPrint('S8 $m');
  }

  final results = <String, Object?>{
    'mode': mode,
    'started': DateTime.now().toIso8601String(),
    'platform': '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    'cpus': Platform.numberOfProcessors,
    'buildMode': kReleaseMode ? 'release' : (kProfileMode ? 'profile' : 'debug'),
    'dart': Platform.version.split(' ').first,
    'workers': o.workers,
    'row': o.lightRows ? 'light' : 'ListTile',
  };

  Future<Never> finish() async {
    try {
      results['finished'] = DateTime.now().toIso8601String();
      final json = JsonEncoder.withIndent('  ', (x) => x is Iterable ? x.toList() : '$x');
      File('${o.out}/s8_$name.json').writeAsStringSync(json.convert(results));
      log('fim');
    } catch (e) {
      log('erro ao gravar o resultado: $e');
    } finally {
      await logSink.flush();
      await logSink.close();
    }
    exit(0);
  }

  try {
    switch (mode) {
      case 'tags' || 'db' || 'mediastore' || 'all':
        if (mode == 'tags' || mode == 'all') {
          final paths = listAudioFiles(o.media);
          results['tags'] = await runTagsBench(paths, workers: o.workers, log: log);
          // O caminho real do app: ler e gravar no banco.
          final dbPath = '${o.out}${Platform.pathSeparator}import.sqlite';
          await deleteDb(dbPath);
          final db = LibraryDb.open(dbPath);
          final tags = await readTagsParallel(paths, workers: o.workers);
          results['import'] = await importTags(db, tags);
          results['importAlbums'] = (await db.albumList().get()).length;
          await db.close();
        }
        if (mode == 'db' || mode == 'all') {
          results['db'] = await runDbBench('${o.out}${Platform.pathSeparator}bench.sqlite', o.n, log: log);
        }
        if (Platform.isAndroid && (mode == 'mediastore' || mode == 'all')) {
          results['mediaStore'] = await runMediaStoreBench(
              allLibrary: o.allLibrary, readOnlyUnder: o.media.first, workers: o.workers, log: log);
        }
        await finish();
      case 'ui' || 'touch':
        await deleteDb(o.dbPath);
        final db = LibraryDb.open(o.dbPath);
        await db.batch((b) => b.insertAll(db.tracks, syntheticTracks(o.n)));
        log('ui: ${o.n} faixas no banco; abrindo a lista');
        appStart.reset();
        final bench = UiBench(
          appStart: appStart,
          touchSeconds: mode == 'touch' ? o.seconds : null,
          log: log,
          onDone: (r) async {
            results['ui'] = r;
            await finish();
          },
        );
        runApp(ProviderScope(
          overrides: [dbProvider.overrideWithValue(db)],
          child: S8App(bench: bench, lightRows: o.lightRows),
        ));
      default:
        final db = LibraryDb.open(o.dbPath);
        if (await db.countTracks().getSingle() == 0) {
          await db.batch((b) => b.insertAll(db.tracks, syntheticTracks(o.n)));
        }
        runApp(ProviderScope(
          overrides: [dbProvider.overrideWithValue(db)],
          child: S8App(lightRows: o.lightRows, actions: [
            (
              'Ler as músicas de teste',
              () async {
                await db.delete(db.tracks).go();
                await importTags(db, await readTagsParallel(listAudioFiles(o.media), workers: o.workers));
              }
            ),
            (
              'Gerar ${o.n} faixas fictícias',
              () async {
                await db.delete(db.tracks).go();
                await db.batch((b) => b.insertAll(db.tracks, syntheticTracks(o.n)));
              }
            ),
          ]),
        ));
    }
  } catch (e, st) {
    results['error'] = '$e';
    log('erro: $e\n$st');
    await finish();
  }
}

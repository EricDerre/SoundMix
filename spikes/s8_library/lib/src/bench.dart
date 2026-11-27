// SPDX-License-Identifier: GPL-3.0-or-later
// Spike S8 — medições da biblioteca: tags, banco e MediaStore.
import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';

import 'db.dart';
import 'fold.dart';
import 'synthetic.dart';
import 'tags.dart';

typedef Log = void Function(String message);

double _ms(Stopwatch sw) => sw.elapsedMicroseconds / 1000;

double _round(double v) => (v * 10).roundToDouble() / 10;

/// Roda [body] [times] vezes e devolve o menor tempo e a mediana (ms).
Future<Map<String, double>> _timed(int times, Future<void> Function() body) async {
  final all = <double>[];
  for (var i = 0; i < times; i++) {
    final sw = Stopwatch()..start();
    await body();
    all.add(_ms(sw));
  }
  all.sort();
  return {'minMs': _round(all.first), 'medianMs': _round(all[all.length ~/ 2])};
}

int _rssMb() => ProcessInfo.currentRss ~/ (1024 * 1024);

// ------------------------------------------------------------------ tags

Map<String, Object?> summarizeTags(List<TrackTags> list) {
  final byFormat = <String, List<TrackTags>>{};
  for (final t in list) {
    byFormat.putIfAbsent(t.format, () => []).add(t);
  }
  int count(List<TrackTags> l, bool Function(TrackTags) f) => l.where(f).length;
  return {
    for (final e in byFormat.entries)
      e.key: {
        'files': e.value.length,
        'errors': count(e.value, (t) => t.error != null),
        'avgMs': _round(e.value.fold<int>(0, (s, t) => s + t.parseMicros) / e.value.length / 1000),
        'maxMs': _round(e.value.map((t) => t.parseMicros).reduce(max) / 1000),
        'title': count(e.value, (t) => t.title != null),
        'artist': count(e.value, (t) => t.artist != null),
        'album': count(e.value, (t) => t.album != null),
        'albumArtist': count(e.value, (t) => t.albumArtist != null),
        'year': count(e.value, (t) => t.year != null),
        'trackNo': count(e.value, (t) => t.trackNo != null),
        'discNo': count(e.value, (t) => t.discNo != null),
        'genre': count(e.value, (t) => t.genre != null),
        'duration': count(e.value, (t) => (t.durationMs ?? 0) > 0),
        'cover': count(e.value, (t) => t.coverBytes > 0),
        'lyrics': count(e.value, (t) => t.lyrics != null),
        'errorMessages': [...{for (final t in e.value.where((t) => t.error != null)) t.error}],
      },
  };
}

/// Lê as tags de [paths] três vezes: um isolate sem capas (tempo por arquivo),
/// [workers] isolates sem capas e [workers] isolates lendo as capas.
Future<Map<String, Object?>> runTagsBench(List<String> paths, {required int workers, required Log log}) async {
  log('tags: ${paths.length} arquivos, $workers isolates');
  final sw = Stopwatch()..start();
  final single = await readTagsParallel(paths, workers: 1);
  final singleMs = _ms(sw);
  sw.reset();
  final parallel = await readTagsParallel(paths, workers: workers);
  final parallelMs = _ms(sw);
  sw.reset();
  final withImages = await readTagsParallel(paths, workers: workers, images: true);
  final imagesMs = _ms(sw);
  final covers = withImages.where((t) => t.coverBytes > 0).toList();
  return {
    'files': paths.length,
    'singleIsolateMs': _round(singleMs),
    'singlePerFileMs': paths.isEmpty ? 0 : _round(singleMs / paths.length),
    'parallelMs': _round(parallelMs),
    'parallelPerFileMs': paths.isEmpty ? 0 : _round(parallelMs / paths.length),
    'parallelWithCoversMs': _round(imagesMs),
    'covers': covers.length,
    'coverAvgKb': covers.isEmpty
        ? 0
        : _round(covers.fold<int>(0, (s, t) => s + t.coverBytes) / covers.length / 1024),
    // Tempo médio por formato sem ler as capas (o caso da varredura).
    'singleAvgMsByFormat': {
      for (final f in {for (final t in single) t.format})
        f: _round(single.where((t) => t.format == f).fold<int>(0, (s, t) => s + t.parseMicros) /
            single.where((t) => t.format == f).length /
            1000),
    },
    'byFormat': summarizeTags(withImages),
    // As três leituras devem dar os mesmos campos (só muda a leitura da imagem).
    'sameFieldsInAllRuns': [
      for (var i = 0; i < single.length; i++)
        for (final other in [parallel[i], withImages[i]])
          single[i].title == other.title &&
              single[i].artist == other.artist &&
              single[i].album == other.album &&
              single[i].durationMs == other.durationMs,
    ].every((x) => x),
  };
}

// ------------------------------------------------------------------ banco

Future<void> deleteDb(String path) async {
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final f = File('$path$suffix');
    if (f.existsSync()) f.deleteSync();
  }
}

/// Quantas faixas o FTS deve achar para [word]: palavras (sem acento) de
/// título, artista ou álbum que começam com [word].
int _expectedMatches(List<TracksCompanion> rows, String word) {
  final split = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
  bool hit(String? text) =>
      text != null && sortKey(text).split(split).any((w) => w.startsWith(word));
  return rows
      .where((r) => hit(r.title.value) || hit(r.artist.value) || hit(r.album.value))
      .length;
}

Future<Map<String, Object?>> runDbBench(String dbPath, int n, {required Log log}) async {
  await deleteDb(dbPath);
  final results = <String, Object?>{'tracks': n, 'dbPath': dbPath.split(RegExp(r'[/\\]')).last};
  final sw = Stopwatch()..start();
  final rows = syntheticTracks(n);
  results['generateMs'] = _round(_ms(sw));

  final db = LibraryDb.open(dbPath);
  try {
    sw.reset();
    results.addAll(await db.sqliteInfo());
    results['openMs'] = _round(_ms(sw));

    log('banco: inserindo $n faixas');
    sw.reset();
    await db.batch((b) => b.insertAll(db.tracks, rows));
    results['insertMs'] = _round(_ms(sw));
    results['count'] = await db.countTracks().getSingle();

    final rss0 = _rssMb();
    sw.reset();
    final all = await db.allTracks().get();
    results['loadAllMs'] = _round(_ms(sw));
    results['loadAllRows'] = all.length;
    results['rssBeforeLoadMb'] = rss0;
    results['rssAfterLoadMb'] = _rssMb();

    log('banco: consultas');
    results['queries'] = {
      'allTracks': await _timed(5, () => db.allTracks().get()),
      'albumList': await _timed(5, () => db.albumList().get()),
      'artistList': await _timed(5, () => db.artistList().get()),
      'folderList': await _timed(5, () => db.folderList().get()),
      'albumTracks': await _timed(5, () => db.albumTracks(all[all.length ~/ 2].sortAlbum).get()),
      'search "cora"': await _timed(5, () => db.searchTracks(ftsQuery('cora'), 200).get()),
      'search "sol lua"': await _timed(5, () => db.searchTracks(ftsQuery('sol lua'), 200).get()),
      'search "xyzw"': await _timed(5, () => db.searchTracks(ftsQuery('xyzw'), 200).get()),
    };
    results['albums'] = (await db.albumList().get()).length;
    results['artists'] = (await db.artistList().get()).length;

    // A busca ignora acentos e maiúsculas: "joao" acha "João", "CORACAO" acha "coração".
    final checks = <String, Object?>{};
    for (final (typed, word) in [('joao', 'joao'), ('CORACAO', 'coracao'), ('acai', 'acai'), ('sertão', 'sertao')]) {
      final got = await db.countSearch(ftsQuery(typed)).getSingle();
      final want = _expectedMatches(rows, word);
      checks[typed] = {'found': got, 'expected': want, 'ok': got == want};
    }
    results['accentInsensitiveSearch'] = checks;

    sw.reset();
    final first = await db.allTracks().watch().first;
    results['watchFirstMs'] = _round(_ms(sw));
    results['watchRows'] = first.length;

    log('banco: atualizando e apagando 1000 faixas');
    sw.reset();
    await db.batch((b) {
      for (var id = 1; id <= 1000; id++) {
        final title = 'Atualizada $id';
        b.update(db.tracks, TracksCompanion(title: Value(title), sortTitle: Value(sortKey(title))),
            where: (t) => t.id.equals(id));
      }
    });
    results['update1000Ms'] = _round(_ms(sw));
    results['searchAfterUpdate'] = await db.countSearch(ftsQuery('atualizada')).getSingle();

    sw.reset();
    await (db.delete(db.tracks)..where((t) => t.id.isBetweenValues(1001, 2000))).go();
    results['delete1000Ms'] = _round(_ms(sw));
    results['countAfterDelete'] = await db.countTracks().getSingle();

    // Confere o índice do FTS contra a tabela depois das mudanças (lança se divergir).
    try {
      await db.customStatement("INSERT INTO tracks_fts (tracks_fts, rank) VALUES ('integrity-check', 1)");
      results['ftsIntegrity'] = 'ok';
    } catch (e) {
      results['ftsIntegrity'] = 'falhou: $e';
    }

    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    results['dbFileKb'] = File(dbPath).lengthSync() ~/ 1024;
  } finally {
    await db.close();
  }
  return results;
}

/// Grava as tags lidas num banco vazio. (No app, a varredura incremental
/// atualiza pelo caminho do arquivo.)
Future<Map<String, Object?>> importTags(LibraryDb db, List<TrackTags> tags) async {
  final ok = tags.where((t) => t.error == null).toList();
  final sw = Stopwatch()..start();
  await db.batch((b) => b.insertAll(db.tracks, [
        for (final t in ok)
          TracksCompanion.insert(
            path: t.path,
            folder: t.folder,
            size: t.size,
            modifiedMs: t.modifiedMs,
            format: t.format,
            title: t.title ?? t.fileTitle,
            artist: Value(t.artist),
            album: Value(t.album),
            albumArtist: Value(t.albumArtist),
            genre: Value(t.genre),
            year: Value(t.year),
            trackNo: Value(t.trackNo),
            discNo: Value(t.discNo),
            durationMs: Value(t.durationMs),
            bitrate: Value(t.bitrate),
            sampleRate: Value(t.sampleRate),
            hasCover: Value(t.coverBytes > 0),
            hasLyrics: Value(t.lyrics != null),
            sortTitle: sortKey(t.title ?? t.fileTitle),
            sortArtist: sortKey(t.artist),
            sortAlbum: sortKey(t.album),
          ),
      ]));
  return {'imported': ok.length, 'skipped': tags.length - ok.length, 'importMs': _round(_ms(sw))};
}

// ------------------------------------------------------------------ MediaStore (Android)

const _mediaStore = MethodChannel('s8/mediastore');

/// Lista as músicas pelo MediaStore e lê as tags de [readOnlyUnder] (ou de
/// tudo, com [allLibrary]). O resultado só tem contagens e tempos, nunca nomes.
Future<Map<String, Object?>> runMediaStoreBench(
    {required bool allLibrary, required String readOnlyUnder, required int workers, required Log log}) async {
  final sw = Stopwatch()..start();
  final res = (await _mediaStore.invokeMapMethod<String, Object?>('list'))!;
  final channelMs = _ms(sw);
  final paths = (res['path']! as List).cast<String>();
  final mimes = (res['mime']! as List).cast<String?>();
  final byMime = <String, int>{};
  for (final m in mimes) {
    byMime[m ?? '?'] = (byMime[m ?? '?'] ?? 0) + 1;
  }
  final toRead = allLibrary ? paths : paths.where((p) => p.startsWith(readOnlyUnder)).toList();
  log('mediastore: ${paths.length} arquivos; lendo tags de ${toRead.length}');
  final tags = await runTagsBench(toRead, workers: workers, log: log);
  return {
    'files': paths.length,
    'queryMs': res['queryMs'],
    'channelMs': _round(channelMs),
    'byMime': byMime,
    'readScope': allLibrary ? 'biblioteca inteira' : readOnlyUnder.split('/').where((s) => s.isNotEmpty).last,
    'tags': tags,
  };
}

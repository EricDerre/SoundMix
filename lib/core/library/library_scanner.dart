// SPDX-License-Identifier: GPL-3.0-or-later
// Varredura incremental da biblioteca (ADR 0006): compara caminho, tamanho e
// data de modificação com o banco e só lê as tags do que é novo ou mudou.
import 'dart:math';

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../text/sort_key.dart';
import 'library_source.dart';
import 'models.dart';
import 'tag_reader.dart';

class ScanResult {
  const ScanResult({
    required this.found,
    required this.changed,
    required this.removed,
    required this.tagFailures,
    required this.elapsed,
  });

  /// Arquivos que a fonte enxergou.
  final int found;

  /// Arquivos novos ou alterados (tags lidas e gravadas).
  final int changed;

  /// Faixas que saíram do banco porque o arquivo sumiu.
  final int removed;

  /// Arquivos cujas tags não puderam ser lidas (entraram com a reserva).
  final int tagFailures;

  final Duration elapsed;
}

class LibraryScanner {
  LibraryScanner({required this.db, required this.source, required this.reader, this.batchSize = 200, int Function()? nowMs})
      : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AppDatabase db;
  final LibrarySource source;
  final TagReader reader;

  /// Quantos arquivos são lidos e gravados de cada vez: a lista vai se
  /// enchendo durante a primeira varredura, que pode levar minutos no celular.
  final int batchSize;

  final int Function() _nowMs;

  /// Com [force], lê de novo as tags de todos os arquivos (reler a biblioteca).
  Future<ScanResult> scan({bool force = false, void Function(int done, int total)? onProgress}) async {
    final sw = Stopwatch()..start();
    final files = await source.listFiles();
    final known = {for (final k in await db.trackStamps().get()) k.path: k};

    final changed = <SourceFile>[];
    final seen = <String>{};
    for (final f in files) {
      seen.add(f.path);
      final k = known[f.path];
      if (force || k == null || k.size != f.size || k.modifiedMs != f.modifiedMs) changed.add(f);
    }
    final removed = [for (final k in known.values) if (!seen.contains(k.path)) k.id];

    var failures = 0;
    onProgress?.call(0, changed.length);
    for (var i = 0; i < changed.length; i += batchSize) {
      final batch = changed.sublist(i, min(i + batchSize, changed.length));
      final tags = await reader.readAll([for (final f in batch) f.path]);
      final now = _nowMs();
      await db.upsertTracks([for (var j = 0; j < batch.length; j++) trackRow(batch[j], tags[j], nowMs: now)]);
      failures += tags.where((t) => t.error != null).length;
      onProgress?.call(min(i + batchSize, changed.length), changed.length);
    }
    if (removed.isNotEmpty) await db.deleteTracks(removed);

    return ScanResult(
      found: files.length,
      changed: changed.length,
      removed: removed.length,
      tagFailures: failures,
      elapsed: sw.elapsed,
    );
  }
}

/// A linha do banco para um arquivo. Se a leitura das tags falhou, usa a
/// reserva: o que a fonte sabe (no Android, o MediaStore) e o nome do arquivo.
TracksCompanion trackRow(SourceFile f, TrackTags t, {required int nowMs}) {
  final ok = t.error == null;
  final title = (ok ? t.title : null) ?? f.title ?? f.fileTitle;
  final artist = ok ? t.artist ?? f.artist : f.artist;
  final album = ok ? t.album ?? f.album : f.album;
  return TracksCompanion.insert(
    path: f.path,
    folder: f.folder,
    size: f.size,
    modifiedMs: f.modifiedMs,
    addedMs: nowMs,
    format: f.format,
    title: title,
    artist: Value(artist),
    album: Value(album),
    albumArtist: Value(ok ? t.albumArtist : null),
    genre: Value(ok ? t.genre : null),
    year: Value(ok ? t.year : null),
    trackNo: Value(ok ? t.trackNo : null),
    discNo: Value(ok ? t.discNo : null),
    durationMs: Value((ok && (t.durationMs ?? 0) > 0) ? t.durationMs : f.durationMs),
    bitrate: Value(ok ? t.bitrate : null),
    sampleRate: Value(ok ? t.sampleRate : null),
    hasCover: Value(t.coverBytes > 0),
    hasLyrics: Value(t.lyrics != null),
    tagsOk: Value(ok),
    sortTitle: sortKey(title),
    sortArtist: sortKey(artist),
    sortAlbum: sortKey(album),
    albumKey: Value(albumKey(album: album, albumArtist: ok ? t.albumArtist : null, folder: f.folder)),
    // Arquivo novo ou alterado: a loudness precisa ser medida de novo.
    loudnessState: const Value(0),
    loudness: const Value(null),
    truePeak: const Value(null),
  );
}

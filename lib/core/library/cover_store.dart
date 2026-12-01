// SPDX-License-Identifier: GPL-3.0-or-later
// Cache das capas: uma por álbum, em duas miniaturas na pasta de dados do app.
import 'dart:io';

import 'package:drift/drift.dart';

import '../db/app_database.dart';
import 'cover_extractor.dart';

class CoverScanResult {
  const CoverScanResult({required this.checked, required this.found, required this.removed, required this.elapsed});

  /// Álbuns procurados nesta passada.
  final int checked;

  /// Desses, quantos tinham capa.
  final int found;

  /// Capas apagadas porque o álbum sumiu da biblioteca.
  final int removed;

  final Duration elapsed;
}

class CoverStore {
  CoverStore({required this.db, required this.extractor, required this.directory, this.parallel = 4, int Function()? nowMs})
      : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final AppDatabase db;
  final CoverExtractor extractor;

  /// A pasta das capas (criada se não existir).
  final Future<Directory> Function() directory;

  /// Quantos álbuns são processados ao mesmo tempo (cada um num isolate).
  final int parallel;

  final int Function() _nowMs;

  /// Caminho de uma miniatura, a partir do nome guardado no banco.
  static String path(String dir, String file, {required bool large}) =>
      '$dir${Platform.pathSeparator}${file}_${large ? 'l' : 's'}.jpg';

  /// Nome estável do arquivo da capa de um álbum (FNV-1a de 64 bits, em hexa).
  static String fileName(String albumKey) {
    var hash = 0xcbf29ce484222325; // os ints do Dart nativo têm 64 bits e dão a volta sozinhos
    for (final unit in albumKey.codeUnits) {
      hash = (hash ^ unit) * 0x100000001b3;
    }
    String half(int v) => (v & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    return half(hash >> 32) + half(hash);
  }

  /// Procura as capas dos álbuns novos e apaga as dos álbuns que sumiram.
  Future<CoverScanResult> update({void Function(int done, int total)? onProgress}) async {
    final sw = Stopwatch()..start();
    final dir = await directory();
    if (!dir.existsSync()) dir.createSync(recursive: true);

    final orphans = await db.orphanCovers().get();
    for (final o in orphans) {
      if (o.file != null) {
        for (final large in [false, true]) {
          final f = File(path(dir.path, o.file!, large: large));
          if (f.existsSync()) f.deleteSync();
        }
      }
    }
    if (orphans.isNotEmpty) {
      await (db.delete(db.albumCovers)..where((c) => c.albumKey.isIn([for (final o in orphans) o.albumKey]))).go();
    }

    final todo = await db.albumsWithoutCoverCheck().get();
    var done = 0, found = 0;
    onProgress?.call(0, todo.length);
    for (var i = 0; i < todo.length; i += parallel) {
      final group = todo.sublist(i, i + parallel > todo.length ? todo.length : i + parallel);
      final results = await Future.wait([
        for (final album in group)
          db.albumSamplePaths(album.albumKey).get().then((paths) => extractor.extract(paths, album.folder ?? '')),
      ]);
      final now = _nowMs();
      final rows = <AlbumCoversCompanion>[];
      for (var j = 0; j < group.length; j++) {
        final key = group[j].albumKey;
        final thumbs = results[j];
        String? file;
        if (thumbs != null) {
          file = fileName(key);
          File(path(dir.path, file, large: false)).writeAsBytesSync(thumbs.small, flush: false);
          File(path(dir.path, file, large: true)).writeAsBytesSync(thumbs.large, flush: false);
          found++;
        }
        rows.add(AlbumCoversCompanion.insert(albumKey: key, file: Value(file), checkedMs: now));
      }
      await db.batch((b) => b.insertAllOnConflictUpdate(db.albumCovers, rows));
      done += group.length;
      onProgress?.call(done, todo.length);
    }
    return CoverScanResult(checked: todo.length, found: found, removed: orphans.length, elapsed: sw.elapsed);
  }

  /// Esquece todas as capas (para procurar de novo ao reler a biblioteca).
  Future<void> clear() async {
    final dir = await directory();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
    await db.delete(db.albumCovers).go();
  }
}

// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';
import 'dart:isolate';

import 'library_source.dart';
import 'models.dart';

/// Extensões que a biblioteca aceita (as que o mpv toca e o leitor de tags entende).
const audioExtensions = {'opus', 'ogg', 'oga', 'm4a', 'mp4', 'aac', 'mp3', 'flac', 'wav', 'webm', 'mka', 'ape', 'aif', 'aiff'};

/// As músicas das pastas escolhidas (Windows). Percorre as pastas num isolate,
/// e uma subpasta sem permissão de leitura é pulada, sem derrubar o resto.
class FolderSource implements LibrarySource {
  FolderSource(this.folders);

  /// As pastas da biblioteca (lidas a cada varredura: a pessoa pode mudá-las).
  final Future<List<String>> Function() folders;

  @override
  Future<List<SourceFile>> listFiles() async {
    final roots = await folders();
    return Isolate.run(() => walkFolders(roots));
  }
}

List<SourceFile> walkFolders(List<String> roots) {
  final out = <SourceFile>[];
  final seen = <String>{};
  final pending = [for (final r in roots) Directory(r)];
  while (pending.isNotEmpty) {
    final dir = pending.removeLast();
    final List<FileSystemEntity> entries;
    try {
      entries = dir.listSync(followLinks: false);
    } on FileSystemException {
      continue;
    }
    for (final e in entries) {
      if (e is Directory) {
        pending.add(e);
      } else if (e is File) {
        final dot = e.path.lastIndexOf('.');
        if (dot < 0 || !audioExtensions.contains(e.path.substring(dot + 1).toLowerCase())) continue;
        if (!seen.add(e.path)) continue;
        final stat = e.statSync();
        out.add(SourceFile(path: e.path, size: stat.size, modifiedMs: stat.modified.millisecondsSinceEpoch));
      }
    }
  }
  return out;
}

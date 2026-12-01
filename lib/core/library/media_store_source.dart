// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/services.dart';

import 'library_source.dart';
import 'models.dart';

/// As músicas que o MediaStore do Android conhece (canal em Kotlin,
/// `MediaStoreChannel.kt`). Precisa da permissão de ler músicas.
class MediaStoreSource implements LibrarySource {
  static const _channel = MethodChannel('soundmix/mediastore');

  @override
  Future<List<SourceFile>> listFiles() async {
    final cols = await _channel.invokeMapMethod<String, Object?>('list') ?? const {};
    final paths = (cols['path'] as List?)?.cast<String>() ?? const [];
    final sizes = (cols['size'] as List?)?.cast<int>() ?? const [];
    final modified = (cols['modifiedMs'] as List?)?.cast<int>() ?? const [];
    final durations = (cols['durationMs'] as List?)?.cast<int>() ?? const [];
    final titles = (cols['title'] as List?)?.cast<String?>() ?? const [];
    final artists = (cols['artist'] as List?)?.cast<String?>() ?? const [];
    final albums = (cols['album'] as List?)?.cast<String?>() ?? const [];
    return [
      for (var i = 0; i < paths.length; i++)
        if (paths[i].isNotEmpty)
          SourceFile(
            path: paths[i],
            size: sizes[i],
            modifiedMs: modified[i],
            durationMs: durations[i] > 0 ? durations[i] : null,
            title: _known(titles[i]),
            artist: _known(artists[i]),
            album: _known(albums[i]),
          ),
    ];
  }

  /// O MediaStore escreve `<unknown>` quando não sabe.
  static String? _known(String? s) => (s == null || s.isEmpty || s == '<unknown>') ? null : s;
}

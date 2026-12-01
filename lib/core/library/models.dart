// SPDX-License-Identifier: GPL-3.0-or-later
// O que a biblioteca sabe de cada arquivo antes de ir para o banco.

final _separator = RegExp(r'[/\\]');

/// Um arquivo de música encontrado pela fonte (MediaStore ou pastas).
class SourceFile {
  const SourceFile({
    required this.path,
    required this.size,
    required this.modifiedMs,
    this.durationMs,
    this.title,
    this.artist,
    this.album,
  });

  final String path;
  final int size;
  final int modifiedMs;

  /// Campos que a fonte já conhece (o MediaStore lê as tags por conta própria).
  /// Servem de reserva quando o nosso leitor falha.
  final int? durationMs;
  final String? title, artist, album;

  /// Extensão em minúsculas, sem o ponto.
  String get format {
    final slash = path.lastIndexOf(_separator);
    final dot = path.lastIndexOf('.');
    return dot > slash ? path.substring(dot + 1).toLowerCase() : '';
  }

  String get folder {
    final slash = path.lastIndexOf(_separator);
    return slash < 0 ? '' : path.substring(0, slash);
  }

  /// Nome do arquivo sem a extensão: o título quando não há outro.
  String get fileTitle {
    final name = path.substring(path.lastIndexOf(_separator) + 1);
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }
}

/// As tags lidas de um arquivo. Só tipos simples, para atravessar isolates.
class TrackTags {
  String? title, artist, album, albumArtist, genre, lyrics;
  int? year, trackNo, discNo, durationMs, bitrate, sampleRate;

  /// Tamanho da capa embutida em bytes (0 = sem capa ou capa não lida).
  int coverBytes = 0;

  /// Por que a leitura falhou (sem o caminho do arquivo). Nulo = deu certo.
  String? error;
}

// SPDX-License-Identifier: GPL-3.0-or-later
// Leitura de tags com o audio_metadata_reader (Dart puro, MIT).
//
// Usa readAllMetadata e mapeia cada formato aqui, porque o readMetadata do
// pacote (1.8.1) põe o TPE2 do MP3 (artista do álbum) no lugar do artista.
import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';

const audioExtensions = {
  'opus', 'ogg', 'oga', 'm4a', 'mp4', 'aac', 'mp3', 'flac', 'wav', 'webm', 'mka', 'ape', 'aif', 'aiff',
};

String extensionOf(String path) {
  final slash = path.lastIndexOf(RegExp(r'[/\\]'));
  final dot = path.lastIndexOf('.');
  return dot > slash ? path.substring(dot + 1).toLowerCase() : '';
}

/// O que a biblioteca guarda de cada arquivo. Só tipos simples, para atravessar
/// isolates sem custo extra.
class TrackTags {
  TrackTags(this.path, this.format, this.size, this.modifiedMs);

  final String path;
  final String format;
  final int size;
  final int modifiedMs;
  String? title, artist, album, albumArtist, genre, lyrics;
  int? year, trackNo, discNo, durationMs, bitrate, sampleRate;

  /// Tamanho da capa embutida em bytes (0 = sem capa ou capa não lida).
  int coverBytes = 0;
  String? error;
  int parseMicros = 0;

  String get folder {
    final slash = path.lastIndexOf(RegExp(r'[/\\]'));
    return slash < 0 ? '' : path.substring(0, slash);
  }

  /// Nome do arquivo sem extensão: o título quando a tag não tem um.
  String get fileTitle {
    final slash = path.lastIndexOf(RegExp(r'[/\\]'));
    final name = path.substring(slash + 1);
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }
}

String? _clean(String? s) {
  final t = s?.replaceAll('\u0000', '').trim();
  return (t == null || t.isEmpty) ? null : t;
}

int? _year(int? y) => (y == null || y <= 0) ? null : y;

/// Lê as tags de um arquivo. Nunca lança: o erro fica em [TrackTags.error].
TrackTags readTags(String path, {bool images = false}) {
  final file = File(path);
  final stat = file.statSync();
  final t = TrackTags(path, extensionOf(path), stat.size, stat.modified.millisecondsSinceEpoch);
  final sw = Stopwatch()..start();
  try {
    switch (readAllMetadata(file, getImage: images)) {
      case final Mp3Metadata m:
        t.title = _clean(m.songName);
        t.artist = _clean(m.leadPerformer) ?? _clean(m.bandOrOrchestra) ?? _clean(m.originalArtist);
        t.albumArtist = _clean(m.bandOrOrchestra);
        t.album = _clean(m.album);
        t.year = _year(m.year) ?? _year(m.originalReleaseYear);
        t.trackNo = m.trackNumber;
        t.discNo = m.discNumber;
        t.genre = _clean(m.genres.firstOrNull);
        t.durationMs = m.duration?.inMilliseconds;
        t.bitrate = m.bitrate;
        t.sampleRate = m.samplerate;
        t.lyrics = _clean(m.lyric);
        t.coverBytes = m.pictures.firstOrNull?.bytes.length ?? 0;
      case final VorbisMetadata m: // FLAC, Ogg Vorbis, Opus e WebM
        t.title = _clean(m.title.firstOrNull);
        t.artist = _clean(m.artist.firstOrNull);
        t.albumArtist = _clean(m.albumArtist.firstOrNull);
        t.album = _clean(m.album.firstOrNull);
        t.year = _year(m.date.firstOrNull?.year);
        t.trackNo = m.trackNumber.firstOrNull;
        t.discNo = m.discNumber;
        t.genre = _clean(m.genres.firstOrNull);
        t.durationMs = m.duration?.inMilliseconds;
        t.bitrate = m.bitrate;
        t.sampleRate = m.sampleRate;
        t.lyrics = _clean(m.lyric);
        t.coverBytes = m.pictures.firstOrNull?.bytes.length ?? 0;
      case final Mp4Metadata m: // M4A (o pacote não lê o artista do álbum, aART)
        t.title = _clean(m.title);
        t.artist = _clean(m.artist);
        t.album = _clean(m.album);
        t.year = _year(m.year?.year);
        t.trackNo = m.trackNumber;
        t.discNo = m.discNumber;
        t.genre = _clean(m.genre);
        t.durationMs = m.duration?.inMilliseconds;
        t.bitrate = m.bitrate;
        t.sampleRate = m.sampleRate;
        t.lyrics = _clean(m.lyrics);
        t.coverBytes = m.picture?.bytes.length ?? 0;
      case final RiffMetadata m: // WAV
        t.title = _clean(m.title);
        t.artist = _clean(m.artist);
        t.album = _clean(m.album);
        t.year = _year(m.year?.year);
        t.trackNo = m.trackNumber;
        t.genre = _clean(m.genre);
        t.durationMs = m.duration?.inMilliseconds;
        t.bitrate = m.bitrate;
        t.sampleRate = m.samplerate;
        t.coverBytes = m.pictures.firstOrNull?.bytes.length ?? 0;
      case final ApeMetadata m:
        t.title = _clean(m.title);
        t.artist = _clean(m.artist);
        t.albumArtist = _clean(m.albumArtist);
        t.album = _clean(m.album);
        t.year = _year(m.date?.year);
        t.trackNo = m.trackNumber;
        t.discNo = m.discNumber;
        t.genre = _clean(m.genres.firstOrNull);
        t.durationMs = m.duration?.inMilliseconds;
        t.bitrate = m.bitrate;
        t.sampleRate = m.sampleRate;
        t.lyrics = _clean(m.lyric);
        t.coverBytes = m.pictures.firstOrNull?.bytes.length ?? 0;
    }
  } catch (e) {
    // Sem o caminho na mensagem: nos testes com a biblioteca real, os nomes
    // dos arquivos são dados pessoais e não vão para o resultado.
    t.error = '$e'.split('\n').first.replaceAll(path, '<arquivo>').replaceAll(t.fileTitle, '<nome>');
  }
  t.parseMicros = sw.elapsedMicroseconds;
  return t;
}

/// Lista os arquivos de áudio de [roots] (recursivo), em ordem.
List<String> listAudioFiles(List<String> roots) {
  final out = <String>[];
  for (final root in roots) {
    final dir = Directory(root);
    if (!dir.existsSync()) continue;
    for (final e in dir.listSync(recursive: true, followLinks: false)) {
      if (e is File && audioExtensions.contains(extensionOf(e.path))) out.add(e.path);
    }
  }
  out.sort();
  return out;
}

/// Lê [paths] em [workers] isolates em paralelo, em blocos contíguos.
Future<List<TrackTags>> readTagsParallel(List<String> paths,
    {required int workers, bool images = false}) async {
  if (paths.isEmpty) return [];
  final n = workers.clamp(1, paths.length);
  final chunk = (paths.length / n).ceil();
  final parts = <Future<List<TrackTags>>>[];
  for (var i = 0; i < paths.length; i += chunk) {
    final slice = paths.sublist(i, (i + chunk).clamp(0, paths.length));
    parts.add(Isolate.run(() => [for (final p in slice) readTags(p, images: images)]));
  }
  return [for (final part in await Future.wait(parts)) ...part];
}

// SPDX-License-Identifier: GPL-3.0-or-later
// Leitor de tags com o audio_metadata_reader (Dart puro, MIT), validado no spike S8.
//
// Usa readAllMetadata e mapeia cada formato aqui: o readMetadata do pacote
// (1.8.1) põe o TPE2 do MP3 (artista do álbum) no lugar do artista.
import 'dart:io';
import 'dart:isolate';
import 'dart:math';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';

import 'models.dart';
import 'tag_reader.dart';

class AudioMetadataTagReader implements TagReader {
  AudioMetadataTagReader({int? workers})
      : workers = workers ?? max(1, min(4, Platform.numberOfProcessors - 1));

  /// Quantos isolates leem ao mesmo tempo (o S8 mediu 4 como bom no celular).
  final int workers;

  @override
  Future<List<TrackTags>> readAll(List<String> paths) async {
    if (paths.isEmpty) return [];
    final n = workers.clamp(1, paths.length);
    final chunk = (paths.length / n).ceil();
    final parts = <Future<List<TrackTags>>>[];
    for (var i = 0; i < paths.length; i += chunk) {
      final slice = paths.sublist(i, min(i + chunk, paths.length));
      parts.add(Isolate.run(() => [for (final p in slice) readTagsSync(p)]));
    }
    return [for (final part in await Future.wait(parts)) ...part];
  }
}

String? _clean(String? s) {
  final t = s?.replaceAll('\u0000', '').trim();
  return (t == null || t.isEmpty) ? null : t;
}

int? _year(int? y) => (y == null || y <= 0) ? null : y;

/// Lê as tags de um arquivo. Nunca lança. Não lê as imagens (é o que mais
/// custa), então [TrackTags.coverBytes] fica 0: as capas entram com o cache de
/// capas (Fase 1, etapa 3).
TrackTags readTagsSync(String path) {
  final t = TrackTags();
  try {
    switch (readAllMetadata(File(path), getImage: false)) {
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
    }
  } catch (e) {
    // Só a primeira linha e sem o caminho: os nomes dos arquivos são dados pessoais.
    final name = path.substring(path.lastIndexOf(RegExp(r'[/\\]')) + 1);
    t.error = '$e'.split('\n').first.replaceAll(path, '<arquivo>').replaceAll(name, '<arquivo>');
  }
  return t;
}

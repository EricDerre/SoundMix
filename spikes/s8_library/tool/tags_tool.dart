// SPDX-License-Identifier: GPL-3.0-or-later
// Ferramenta do spike S8 (Dart puro, roda com `dart run tool/tags_tool.dart`):
//   check <pasta>...           mostra as tags lidas de cada arquivo (e o erro, se houver)
//   fixtures <origem> <destino> copia os arquivos de teste e grava tags conhecidas neles,
//                               com artista e artista do álbum diferentes
// ignore_for_file: avoid_print (ferramenta de linha de comando)
import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:s8_library/src/tags.dart';

void main(List<String> args) {
  if (args.length >= 2 && args.first == 'check') {
    for (final path in listAudioFiles(args.sublist(1))) {
      final t = readTags(path, images: true);
      final name = path.split(RegExp(r'[/\\]')).last;
      print('${t.format.padRight(5)} ${(t.parseMicros / 1000).toStringAsFixed(1).padLeft(6)} ms  $name');
      if (t.error != null) {
        try {
          readAllMetadata(File(path));
        } catch (e) {
          print('      ERRO: $e');
        }
        continue;
      }
      print('      título=${t.title} | artista=${t.artist} | álbum=${t.album} | '
          'art.álbum=${t.albumArtist} | ano=${t.year} | faixa=${t.trackNo} | disco=${t.discNo} | '
          'gênero=${t.genre} | duração=${t.durationMs} ms | capa=${t.coverBytes} B | '
          'letra=${t.lyrics?.replaceAll('\n', '/')}');
    }
  } else if (args.length == 3 && args.first == 'fixtures') {
    final out = Directory(args[2])..createSync(recursive: true);
    for (final src in listAudioFiles([args[1]])) {
      final ext = extensionOf(src);
      final dest = File('${out.path}${Platform.pathSeparator}fixture.$ext');
      File(src).copySync(dest.path);
      try {
        updateMetadata(dest, (m) {
          switch (m) {
            case final Mp3Metadata m:
              m.songName = 'Canção de teste $ext';
              m.leadPerformer = 'João Artista'; // TPE1
              m.bandOrOrchestra = 'Vários Artistas'; // TPE2 = artista do álbum
              m.album = 'Álbum Fixture';
              m.year = 2024;
              m.trackNumber = 3;
              m.trackTotal = 12;
              m.discNumber = 1;
              m.totalDics = 2;
              m.genres = ['MPB'];
              m.lyric = 'Linha um\nLinha dois';
            case final VorbisMetadata m:
              m.title = ['Canção de teste $ext'];
              m.artist = ['João Artista'];
              m.albumArtist = ['Vários Artistas'];
              m.album = ['Álbum Fixture'];
              m.date = [DateTime(2024)];
              m.trackNumber = [3];
              m.trackTotal = 12;
              m.discNumber = 1;
              m.discTotal = 2;
              m.genres = ['MPB'];
              m.lyric = 'Linha um\nLinha dois';
            case final Mp4Metadata m:
              m.title = 'Canção de teste $ext';
              m.artist = 'João Artista';
              m.album = 'Álbum Fixture';
              m.year = DateTime(2024);
              m.trackNumber = 3;
              m.totalTracks = 12;
              m.discNumber = 1;
              m.totalDiscs = 2;
              m.genre = 'MPB';
              m.lyrics = 'Linha um\nLinha dois';
            case final RiffMetadata m:
              m.title = 'Canção de teste $ext';
              m.artist = 'João Artista';
              m.album = 'Álbum Fixture';
              m.year = DateTime(2024);
              m.trackNumber = 3;
              m.genre = 'MPB';
            case final ApeMetadata m:
              m.title = 'Canção de teste $ext';
              m.artist = 'João Artista';
              m.albumArtist = 'Vários Artistas';
              m.album = 'Álbum Fixture';
          }
        });
        print('ok    ${dest.path}');
      } catch (e) {
        print('falhou ${dest.path}: $e');
      }
    }
  } else {
    print('uso: check <pasta>... | fixtures <origem> <destino>');
    exitCode = 64;
  }
}

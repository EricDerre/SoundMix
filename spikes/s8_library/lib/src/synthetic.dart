// SPDX-License-Identifier: GPL-3.0-or-later
// Biblioteca fictícia para medir o banco e a lista sem precisar de milhares
// de arquivos: ~12 faixas por álbum, ~1,3 álbum por artista, palavras com acento.
import 'dart:math';

import 'package:drift/drift.dart';

import 'db.dart';
import 'fold.dart';

const _words = [
  'amor', 'coração', 'saudade', 'noite', 'céu', 'mar', 'luz', 'canção', 'vida', 'sol',
  'estrela', 'lua', 'tempo', 'sonho', 'fogo', 'água', 'vento', 'música', 'dança', 'festa',
  'chão', 'mão', 'paixão', 'ilusão', 'manhã', 'avó', 'pôr', 'você', 'açaí', 'sertão',
  'love', 'night', 'dream', 'fire', 'heart', 'rain', 'city', 'road', 'light', 'blue',
  'golden', 'river', 'shadow', 'echo', 'storm', 'silver', 'ocean', 'garden', 'wild', 'home',
];
const _names = [
  'João', 'José', 'Ângela', 'Élis', 'Lúcia', 'Caetano', 'Gal', 'Tom', 'Marisa', 'Djavan',
  'Ana', 'Pedro', 'Clara', 'Luíza', 'Renato', 'Cássia', 'Milton', 'Rita', 'Jorge', 'Zé',
];
const _surnames = [
  'Silva', 'Souza', 'Gonçalves', 'Araújo', 'Conceição', 'Brandão', 'Lima', 'Pereira',
  'Moraes', 'Simões', 'Assunção', 'Ribeiro', 'Gil', 'Veloso', 'Nascimento', 'Lins',
];
const _genres = ['MPB', 'Samba', 'Rock', 'Pop', 'Forró', 'Jazz', 'Eletrônica', 'Sertanejo', 'Clássica'];

String _phrase(Random r, int min, int max) {
  final n = min + r.nextInt(max - min + 1);
  final w = [for (var i = 0; i < n; i++) _words[r.nextInt(_words.length)]];
  return w.join(' ').replaceRange(0, 1, w.first[0].toUpperCase());
}

/// Gera [count] faixas determinísticas (mesma semente = mesma biblioteca).
List<TracksCompanion> syntheticTracks(int count, {int seed = 42}) {
  final r = Random(seed);
  final artists = [
    for (var i = 0; i < max(1, count ~/ 16); i++)
      '${_names[r.nextInt(_names.length)]} ${_surnames[r.nextInt(_surnames.length)]}'
          '${r.nextInt(4) == 0 ? ' & Banda' : ''} ${i + 1}',
  ];
  final out = <TracksCompanion>[];
  var albumNo = 0;
  while (out.length < count) {
    albumNo++;
    final artist = artists[r.nextInt(artists.length)];
    final album = '${_phrase(r, 1, 3)} $albumNo';
    final year = 1960 + r.nextInt(66);
    final genre = _genres[r.nextInt(_genres.length)];
    final folder = '/storage/emulated/0/Music/$artist/$album';
    final tracks = 8 + r.nextInt(8);
    for (var t = 1; t <= tracks && out.length < count; t++) {
      final title = _phrase(r, 1, 4);
      out.add(TracksCompanion.insert(
        path: '$folder/${t.toString().padLeft(2, '0')} $title.opus',
        folder: folder,
        size: 3000000 + r.nextInt(6000000),
        modifiedMs: 1700000000000 + r.nextInt(60000000) * 1000,
        format: 'opus',
        title: title,
        artist: Value(artist),
        album: Value(album),
        albumArtist: Value(artist),
        genre: Value(genre),
        year: Value(year),
        trackNo: Value(t),
        discNo: const Value(1),
        durationMs: Value(120000 + r.nextInt(300000)),
        bitrate: const Value(160000),
        sampleRate: const Value(48000),
        hasCover: Value(r.nextInt(10) > 0),
        sortTitle: sortKey(title),
        sortArtist: sortKey(artist),
        sortAlbum: sortKey(album),
      ));
    }
  }
  return out;
}

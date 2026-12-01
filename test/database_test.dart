// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/text/sort_key.dart';

import 'fakes.dart';

TracksCompanion _row(String path, String title,
        {String? artist, String? album, String? albumArtist, String? genre, String folder = '/m', int addedMs = 1}) =>
    TracksCompanion.insert(
      path: path,
      folder: folder,
      size: 10,
      modifiedMs: 1,
      addedMs: addedMs,
      format: 'opus',
      title: title,
      artist: Value(artist),
      album: Value(album),
      albumArtist: Value(albumArtist),
      genre: Value(genre),
      sortTitle: sortKey(title),
      sortArtist: sortKey(artist),
      sortAlbum: sortKey(album),
      albumKey: Value(albumKey(album: album, albumArtist: albumArtist, folder: folder)),
    );

void main() {
  late AppDatabase db;

  setUp(() => db = memoryDatabase());
  tearDown(() => db.close());

  test('a busca ignora acentos e maiúsculas', () async {
    await db.upsertTracks([
      _row('/m/1.opus', 'Coração Selvagem', artist: 'João'),
      _row('/m/2.opus', 'Outra', artist: 'Maria'),
    ]);
    final found = await db.searchTracks(ftsQuery('CORACAO'), 10).get();
    expect(found.map((t) => t.title), ['Coração Selvagem']);
    expect((await db.searchTracks(ftsQuery('joao'), 10).get()).length, 1);
  });

  test('gravar de novo o mesmo caminho atualiza e mantém id e data de entrada', () async {
    await db.upsertTracks([_row('/m/1.opus', 'Antigo', addedMs: 100)]);
    final before = (await db.allTracks().get()).single;
    await db.upsertTracks([_row('/m/1.opus', 'Novo', addedMs: 999)]);
    final after = (await db.allTracks().get()).single;
    expect(after.id, before.id);
    expect(after.title, 'Novo');
    expect(after.addedMs, 100);
    // O índice de busca acompanha a atualização.
    expect(await db.searchTracks(ftsQuery('antigo'), 10).get(), isEmpty);
    expect((await db.searchTracks(ftsQuery('novo'), 10).get()).length, 1);
  });

  test('a lista vem em ordem de título sem acentos', () async {
    await db.upsertTracks([_row('/m/b', 'Bossa'), _row('/m/a', 'Água'), _row('/m/c', 'amor')]);
    expect((await db.allTracks().get()).map((t) => t.title), ['Água', 'amor', 'Bossa']);
  });

  test('apagar remove também do índice de busca', () async {
    await db.upsertTracks([_row('/m/1', 'Saudade')]);
    await db.deleteTracks([(await db.allTracks().get()).single.id]);
    expect(await db.searchTracks(ftsQuery('saudade'), 10).get(), isEmpty);
    expect(await db.countTracks().getSingle(), 0);
  });

  test('configurações: gravar, ler e trocar', () async {
    expect(await db.setting('theme'), isNull);
    await db.putSetting('theme', 'dark');
    await db.putSetting('theme', 'light');
    expect(await db.setting('theme'), 'light');
  });

  test('álbuns: coletânea sem artista do álbum vira "vários artistas"', () async {
    await db.upsertTracks([
      _row('/c/1', 'Um', artist: 'Ana', album: 'Coletânea', folder: '/c'),
      _row('/c/2', 'Dois', artist: 'Bia', album: 'Coletânea', folder: '/c'),
      _row('/d/1', 'Três', artist: 'Caio', album: 'Disco', albumArtist: 'Caio', folder: '/d'),
    ]);
    final albums = await db.albumList().get();
    expect(albums.map((a) => (a.album, a.artist, a.tracks)), [('Coletânea', null, 2), ('Disco', 'Caio', 1)]);
    final tracks = await db.albumTracks(albums.first.albumKey).get();
    expect(tracks.map((t) => t.title).toSet(), {'Um', 'Dois'});
  });

  test('gêneros e busca de álbuns e artistas sem acento', () async {
    await db.upsertTracks([
      _row('/m/1', 'Um', artist: 'João', album: 'Coração', genre: 'MPB'),
      _row('/m/2', 'Dois', artist: 'Ana'),
    ]);
    final genres = await db.genreList().get();
    expect(genres.map((g) => (g.genre, g.tracks)), [('MPB', 1), ('', 1)]);
    expect((await db.searchAlbums(likePattern('coracao'), 10).get()).single.album, 'Coração');
    expect((await db.searchArtists(likePattern('JOAO'), 10).get()).single.artist, 'João');
  });
}

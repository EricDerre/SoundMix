// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/text/sort_key.dart';

import 'fakes.dart';

TracksCompanion _row(String path, String title, {String? artist, int addedMs = 1}) => TracksCompanion.insert(
      path: path,
      folder: '/m',
      size: 10,
      modifiedMs: 1,
      addedMs: addedMs,
      format: 'opus',
      title: title,
      artist: Value(artist),
      sortTitle: sortKey(title),
      sortArtist: sortKey(artist),
      sortAlbum: '',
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
}

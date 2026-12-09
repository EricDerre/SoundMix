// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/text/sort_key.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('1 → atual calcula a chave de álbum das faixas que já existiam', () async {
    final schema = await verifier.schemaAt(1);
    final old = schema.rawDatabase; // o mesmo banco que o newConnection usa
    // O banco de teste do drift não cria os gatilhos; um banco v1 de verdade
    // tem os da foto do esquema (drift_schemas/app_database/drift_schema_v1.json).
    final snapshot = jsonDecode(File('drift_schemas/app_database/drift_schema_v1.json').readAsStringSync()) as Map;
    for (final e in (snapshot['entities'] as List).cast<Map>().where((e) => e['type'] == 'trigger')) {
      old.execute((e['data'] as Map)['sql'] as String);
    }
    void add(int id, String path, String folder, String? album, String? albumArtist) => old.execute(
          'INSERT INTO tracks (id, path, folder, size, modified_ms, added_ms, format, title, album, album_artist, '
          'sort_title, sort_artist, sort_album) VALUES (?, ?, ?, 1, 1, 1, ?, ?, ?, ?, ?, ?, ?)',
          [id, path, folder, 'opus', 'Faixa $id', album, albumArtist, 'faixa $id', '', ''],
        );
    add(1, '/m/a/1.opus', '/m/a', 'Álbum Um', 'Vários Artistas');
    add(2, '/m/b/2.opus', '/m/b', 'Greatest Hits', null);
    add(3, '/m/c/3.opus', '/m/c', null, null);

    final db = AppDatabase(schema.newConnection());
    // Migra até a versão atual (passa pelo passo 1 → 2): a classe de dados
    // das faixas é a da versão atual.
    await verifier.migrateAndValidate(db, db.schemaVersion);
    final keys = {for (final t in await db.select(db.tracks).get()) t.id: t.albumKey};
    expect(keys[1], 'album um\u0001varios artistas');
    expect(keys[2], 'greatest hits\u0001/m/b');
    expect(keys[3], '');
    // A busca continua valendo para as faixas antigas.
    expect((await db.searchTracks(ftsQuery('faixa'), 10).get()).length, 3);
    // O gatilho novo só reindexa quando muda um campo da busca.
    final update = await db.customSelect("SELECT sql FROM sqlite_master WHERE name = 'tracks_fts_update'").getSingle();
    expect(update.read<String>('sql'), contains('UPDATE OF title, artist, album'));
    await db.customStatement("UPDATE tracks SET title = 'Renomeada' WHERE id = 1");
    expect((await db.searchTracks(ftsQuery('renomeada'), 10).get()).single.id, 1);
    await db.close();
  });

  test('3 → 4 começa com a loudness por medir', () async {
    final schema = await verifier.schemaAt(3);
    schema.rawDatabase.execute(
      'INSERT INTO tracks (id, path, folder, size, modified_ms, added_ms, format, title, '
      'sort_title, sort_artist, sort_album) VALUES (1, ?, ?, 1, 1, 1, ?, ?, ?, ?, ?)',
      ['/m/a.opus', '/m', 'opus', 'A', 'a', '', ''],
    );
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 4);
    final t = (await db.select(db.tracks).get()).single;
    expect((t.loudnessState, t.loudness, t.truePeak), (0, null, null));
    await db.close();
  });
}

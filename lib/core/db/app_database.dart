// SPDX-License-Identifier: GPL-3.0-or-later
// Banco do SoundMix: drift com o SQLite empacotado pelo pacote sqlite3 (ADR 0006).
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../text/sort_key.dart';
import 'app_database.steps.dart';

part 'app_database.g.dart';

@DriftDatabase(include: {'library.drift'})
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Abre o banco do app num isolate próprio do drift. Fica na pasta de dados
  /// do app: interna no Android, `%APPDATA%` no Windows.
  factory AppDatabase.open() => AppDatabase(driftDatabase(
        name: 'soundmix',
        native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
      ));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: stepByStep(
          // v2: chave de álbum, tabela de capas, índices novos e o gatilho da
          // busca só para título, artista e álbum.
          from1To2: (m, schema) async {
            await m.addColumn(schema.tracks, schema.tracks.albumKey);
            await m.createTable(schema.albumCovers);
            await m.drop(Index('tracks_by_album', ''));
            await m.createIndex(schema.tracksByAlbumKey);
            await m.createIndex(schema.tracksByGenre);
            await m.drop(tracksFtsUpdate);
            await m.createTrigger(tracksFtsUpdate);
            await _fillAlbumKeys();
          },
        ),
        beforeOpen: (details) async {
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA synchronous = NORMAL');
        },
      );

  /// Calcula a chave de álbum das faixas que já estavam no banco (migração 1→2).
  Future<void> _fillAlbumKeys() async {
    final rows = await customSelect('SELECT id, album, album_artist, folder FROM tracks').get();
    await batch((b) {
      for (final r in rows) {
        final key = albumKey(
          album: r.read<String?>('album'),
          albumArtist: r.read<String?>('album_artist'),
          folder: r.read<String>('folder'),
        );
        b.customStatement('UPDATE tracks SET album_key = ? WHERE id = ?', [key, r.read<int>('id')]);
      }
    });
  }

  /// Grava faixas novas ou alteradas, pelo caminho do arquivo. Uma faixa que
  /// já existia mantém o id e a data em que entrou na biblioteca.
  Future<void> upsertTracks(List<TracksCompanion> rows) => batch((b) {
        for (final row in rows) {
          b.insert(
            tracks,
            row,
            onConflict: DoUpdate((_) => row.copyWith(addedMs: const Value.absent()), target: [tracks.path]),
          );
        }
      });

  Future<void> deleteTracks(List<int> ids) async {
    for (var i = 0; i < ids.length; i += 500) {
      final part = ids.sublist(i, i + 500 > ids.length ? ids.length : i + 500);
      await (delete(tracks)..where((t) => t.id.isIn(part))).go();
    }
  }

  Future<String?> setting(String name) => settingValue(name).getSingleOrNull();

  Stream<String?> watchSetting(String name) => settingValue(name).watchSingleOrNull();

  Future<void> putSetting(String name, String value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(name: name, value: value));
}

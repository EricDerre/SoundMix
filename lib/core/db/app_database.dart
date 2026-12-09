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
  int get schemaVersion => 4;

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
          // v3: filas de reprodução.
          from2To3: (m, schema) async {
            await m.createTable(schema.queues);
            await m.createTable(schema.queueItems);
            await m.createIndex(schema.queueItemsByTrack);
          },
          // v4: loudness de cada faixa (nivelamento de volume).
          from3To4: (m, schema) async {
            await m.addColumn(schema.tracks, schema.tracks.loudnessState);
            await m.addColumn(schema.tracks, schema.tracks.loudness);
            await m.addColumn(schema.tracks, schema.tracks.truePeak);
          },
        ),
        beforeOpen: (details) async {
          // As filas somem com as faixas apagadas (ON DELETE CASCADE).
          await customStatement('PRAGMA foreign_keys = ON');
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

  // ---------------------------------------------------------------- filas

  /// Quantas filas ficam guardadas (como no Musicolet): as mais antigas saem.
  static const maxQueues = 20;

  /// Cria uma fila com [trackIds] e devolve o id.
  Future<int> createQueue(String name, List<int> trackIds, {required int nowMs, int position = 0}) =>
      transaction(() async {
        final id = await into(queues)
            .insert(QueuesCompanion.insert(name: Value(name), position: Value(position), updatedMs: nowMs));
        await _writeQueueItems(id, trackIds);
        final old = await customSelect(
          'SELECT id FROM queues ORDER BY updated_ms DESC, id DESC LIMIT -1 OFFSET ?',
          variables: [Variable.withInt(maxQueues)],
          readsFrom: {queues},
        ).get();
        for (final row in old) {
          await (delete(queues)..where((q) => q.id.equals(row.read<int>('id')))).go();
        }
        return id;
      });

  /// Regrava as faixas de uma fila, na ordem.
  Future<void> setQueueItems(int queueId, List<int> trackIds) => transaction(() async {
        await (delete(queueItems)..where((i) => i.queueId.equals(queueId))).go();
        await _writeQueueItems(queueId, trackIds);
      });

  Future<void> _writeQueueItems(int queueId, List<int> trackIds) => batch((b) => b.insertAll(queueItems, [
        for (var i = 0; i < trackIds.length; i++) QueueItemsCompanion.insert(queueId: queueId, idx: i, trackId: trackIds[i]),
      ]));

  /// Guarda a faixa atual e o ponto dela (para retomar de onde parou).
  Future<void> saveQueuePosition(int queueId, {required int position, required int positionMs, required int nowMs}) =>
      (update(queues)..where((q) => q.id.equals(queueId))).write(
        QueuesCompanion(position: Value(position), positionMs: Value(positionMs), updatedMs: Value(nowMs)),
      );

  Future<Queue?> queueById(int id) => (select(queues)..where((q) => q.id.equals(id))).getSingleOrNull();

  Future<void> deleteQueue(int id) => (delete(queues)..where((q) => q.id.equals(id))).go();

  // ---------------------------------------------------------------- loudness

  /// Guarda a medição de uma faixa ([loudness] nulo = não deu para medir).
  Future<void> saveLoudness(int trackId, {double? loudness, double? truePeak}) =>
      (update(tracks)..where((t) => t.id.equals(trackId))).write(TracksCompanion(
        loudnessState: Value(loudness == null ? 2 : 1),
        loudness: Value(loudness),
        truePeak: Value(truePeak),
      ));

  /// Volta para "a medir" as faixas que não deu para medir.
  Future<void> retryFailedLoudness() =>
      (update(tracks)..where((t) => t.loudnessState.equals(2))).write(const TracksCompanion(loudnessState: Value(0)));

  /// Esquece todas as medições, para medir de novo.
  Future<void> resetLoudness() => update(tracks).write(const TracksCompanion(
        loudnessState: Value(0),
        loudness: Value(null),
        truePeak: Value(null),
      ));

  // ---------------------------------------------------------------- configurações

  Future<String?> setting(String name) => settingValue(name).getSingleOrNull();

  Stream<String?> watchSetting(String name) => settingValue(name).watchSingleOrNull();

  Future<void> putSetting(String name, String value) =>
      into(settings).insertOnConflictUpdate(SettingsCompanion.insert(name: name, value: value));
}

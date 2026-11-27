// SPDX-License-Identifier: GPL-3.0-or-later
// Spike S8 — banco da biblioteca com drift (SQLite empacotado pelo pacote sqlite3).
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'db.g.dart';

@DriftDatabase(include: {'library.drift'})
class LibraryDb extends _$LibraryDb {
  LibraryDb(super.e);

  /// Abre (ou cria) o banco no arquivo [path]. O drift roda o SQLite num
  /// isolate próprio, então as consultas não travam a tela.
  factory LibraryDb.open(String path) => LibraryDb(driftDatabase(
        name: 'library',
        native: DriftNativeOptions(databasePath: () async => path),
      ));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA synchronous = NORMAL');
        },
      );

  /// Versão do SQLite em uso e se o FTS5 está compilado nele.
  Future<Map<String, Object?>> sqliteInfo() async {
    final version = await customSelect('SELECT sqlite_version() AS v').getSingle();
    final fts5 = await customSelect(
            "SELECT sqlite_compileoption_used('ENABLE_FTS5') AS f")
        .getSingle();
    return {
      'sqliteVersion': version.read<String>('v'),
      'fts5': fts5.read<int>('f') == 1,
    };
  }
}

/// Monta a consulta do FTS5 a partir do que a pessoa digitou: cada palavra
/// vira um prefixo entre aspas ("cora" acha "coração"), e todas precisam aparecer.
String ftsQuery(String input) {
  final words = input
      .split(RegExp(r'\s+'))
      .map((w) => w.replaceAll('"', '').trim())
      .where((w) => w.isNotEmpty);
  return words.map((w) => '"$w"*').join(' ');
}

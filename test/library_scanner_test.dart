// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_test/flutter_test.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/library/library_scanner.dart';
import 'package:soundmix/core/library/models.dart';

import 'fakes.dart';

SourceFile _file(String path, {int size = 100, int modified = 1, String? title, int? durationMs}) =>
    SourceFile(path: path, size: size, modifiedMs: modified, title: title, durationMs: durationMs);

void main() {
  late AppDatabase db;
  late FakeSource source;
  late FakeTagReader reader;
  late LibraryScanner scanner;

  setUp(() {
    db = memoryDatabase();
    source = FakeSource();
    reader = FakeTagReader();
    scanner = LibraryScanner(db: db, source: source, reader: reader, batchSize: 2, nowMs: () => 42);
  });
  tearDown(() => db.close());

  test('primeira varredura lê tudo e grava em lotes', () async {
    source.files = [_file('/m/a.opus'), _file('/m/b.mp3'), _file('/m/c.flac')];
    reader.tags['/m/a.opus'] = TrackTags()
      ..title = 'Alvorada'
      ..artist = 'Cartola'
      ..album = 'Verde que te quero rosa';
    final progress = <String>[];
    final r = await scanner.scan(onProgress: (d, t) => progress.add('$d/$t'));
    expect((r.found, r.changed, r.removed), (3, 3, 0));
    expect(progress, ['0/3', '2/3', '3/3']);
    final tracks = await db.allTracks().get();
    expect(tracks.map((t) => t.title), ['Alvorada', 'b', 'c']);
    expect(tracks.firstWhere((t) => t.path == '/m/a.opus').artist, 'Cartola');
    expect(tracks.firstWhere((t) => t.path == '/m/a.opus').albumKey, 'verde que te quero rosa\u0001/m');
    // Sem título nas tags, vale o nome do arquivo.
    expect(tracks.firstWhere((t) => t.path == '/m/c.flac').title, 'c');
  });

  test('depois, só lê o que é novo ou mudou, e tira o que sumiu', () async {
    source.files = [_file('/m/a.opus'), _file('/m/b.mp3')];
    await scanner.scan();
    reader.reads.clear();

    source.files = [_file('/m/a.opus', modified: 2), _file('/m/novo.opus')];
    final r = await scanner.scan();
    expect(reader.reads, ['/m/a.opus', '/m/novo.opus']);
    expect((r.changed, r.removed), (2, 1));
    expect((await db.allTracks().get()).map((t) => t.path).toSet(), {'/m/a.opus', '/m/novo.opus'});
  });

  test('sem mudanças, não lê nada', () async {
    source.files = [_file('/m/a.opus')];
    await scanner.scan();
    reader.reads.clear();
    final r = await scanner.scan();
    expect(reader.reads, isEmpty);
    expect(r.changed, 0);
  });

  test('tag ilegível: entra com a reserva da fonte e fica marcada', () async {
    source.files = [_file('/m/ruim.opus', title: 'Título do MediaStore', durationMs: 180000)];
    reader.failing.add('/m/ruim.opus');
    final r = await scanner.scan();
    expect(r.tagFailures, 1);
    final t = (await db.allTracks().get()).single;
    expect(t.title, 'Título do MediaStore');
    expect(t.durationMs, 180000);
    expect(t.tagsOk, isFalse);
  });
}

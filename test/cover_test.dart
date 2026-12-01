// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/library/cover_extractor.dart';
import 'package:soundmix/core/library/cover_store.dart';
import 'package:soundmix/core/text/sort_key.dart';

import 'fakes.dart';

TracksCompanion _track(String path, String folder, String album) => TracksCompanion.insert(
      path: path,
      folder: folder,
      size: 1,
      modifiedMs: 1,
      addedMs: 1,
      format: 'mp3',
      title: path,
      album: Value(album),
      sortTitle: sortKey(path),
      sortArtist: '',
      sortAlbum: sortKey(album),
      albumKey: Value(albumKey(album: album, folder: folder)),
    );

void main() {
  late Directory tmp;

  setUp(() => tmp = Directory.systemTemp.createTempSync('soundmix_cover_'));
  tearDown(() => tmp.deleteSync(recursive: true));

  group('extractCoverSync', () {
    test('acha cover.jpg na pasta e reduz para 128 e 512, quadradas', () {
      final photo = img.Image(width: 900, height: 600);
      img.fill(photo, color: img.ColorRgb8(200, 30, 30));
      File('${tmp.path}/Cover.JPG').writeAsBytesSync(img.encodeJpg(photo));
      final thumbs = extractCoverSync(const [], tmp.path, folderImages: true)!;
      final small = img.decodeJpg(thumbs.small)!;
      final large = img.decodeJpg(thumbs.large)!;
      expect((small.width, small.height), (smallCoverSize, smallCoverSize));
      expect((large.width, large.height), (largeCoverSize, largeCoverSize));
    });

    test('sem permissão de ler imagens da pasta (Android), não procura nela', () {
      File('${tmp.path}/folder.png').writeAsBytesSync(img.encodePng(img.Image(width: 10, height: 10)));
      expect(extractCoverSync(const [], tmp.path, folderImages: false), isNull);
    });

    test('arquivo de música estragado não derruba nada', () {
      File('${tmp.path}/ruim.mp3').writeAsBytesSync([1, 2, 3]);
      expect(extractCoverSync(['${tmp.path}/ruim.mp3'], tmp.path, folderImages: true), isNull);
    });
  });

  group('CoverStore', () {
    late AppDatabase db;
    late FakeCoverExtractor extractor;
    late CoverStore store;
    late Directory covers;

    setUp(() {
      db = memoryDatabase();
      extractor = FakeCoverExtractor();
      covers = Directory('${tmp.path}/covers');
      store = CoverStore(db: db, extractor: extractor, directory: () async => covers, nowMs: () => 7);
    });
    tearDown(() => db.close());

    test('procura cada álbum uma vez, grava as miniaturas e lembra dos sem capa', () async {
      extractor.withCover.add('/m/a');
      await db.upsertTracks([_track('/m/a/1.mp3', '/m/a', 'Com Capa'), _track('/m/b/1.mp3', '/m/b', 'Sem Capa')]);
      final r = await store.update();
      expect((r.checked, r.found), (2, 1));
      final files = await db.coverFiles().get();
      expect(files.single.albumKey, albumKey(album: 'Com Capa', folder: '/m/a'));
      expect(File(CoverStore.path(covers.path, files.single.file!, large: true)).readAsBytesSync(), [4, 5, 6]);

      extractor.calls.clear();
      expect((await store.update()).checked, 0);
      expect(extractor.calls, isEmpty);
    });

    test('apaga a capa quando o álbum some da biblioteca', () async {
      extractor.withCover.add('/m/a');
      await db.upsertTracks([_track('/m/a/1.mp3', '/m/a', 'Com Capa')]);
      await store.update();
      final file = (await db.coverFiles().get()).single.file!;
      await db.deleteTracks([(await db.allTracks().get()).single.id]);
      final r = await store.update();
      expect(r.removed, 1);
      expect(File(CoverStore.path(covers.path, file, large: false)).existsSync(), isFalse);
      expect(await db.coverFiles().get(), isEmpty);
    });

    test('o nome do arquivo é estável e só tem hexa', () {
      final name = CoverStore.fileName('album\u0001artista');
      expect(name, CoverStore.fileName('album\u0001artista'));
      expect(name, matches(RegExp(r'^[0-9a-f]{16}$')));
      expect(name, isNot(CoverStore.fileName('album\u0001outro')));
    });
  });
}

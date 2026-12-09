// SPDX-License-Identifier: GPL-3.0-or-later
// Os serviços do núcleo, entregues às telas pelo Riverpod (sem geração de código,
// ADR 0006). O main() abre o banco e o motor e os passa pelo ProviderScope.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'audio/audio_engine.dart';
import 'db/app_database.dart';
import 'library/audio_metadata_tag_reader.dart';
import 'library/cover_extractor.dart';
import 'library/cover_store.dart';
import 'library/folder_source.dart';
import 'library/library_scanner.dart';
import 'library/library_source.dart';
import 'library/media_store_source.dart';
import 'library/tag_reader.dart';
import 'playback/leveler.dart';
import 'playback/queue_player.dart';
import 'settings/settings_repository.dart';

final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('aberto no main()'));

final audioEngineProvider = Provider<AudioEngine>((ref) => throw UnimplementedError('criado no main()'));

/// A fila de reprodução (criada e retomada no main()).
final queuePlayerProvider = Provider<QueuePlayer>((ref) => throw UnimplementedError('criada no main()'));

/// O nivelamento de volume entre músicas (criado no main()).
final levelerProvider = Provider<Leveler>((ref) => throw UnimplementedError('criado no main()'));

final settingsProvider = Provider<SettingsRepository>((ref) => SettingsRepository(ref.watch(databaseProvider)));

final librarySourceProvider = Provider<LibrarySource>((ref) {
  if (Platform.isAndroid) return MediaStoreSource();
  final settings = ref.watch(settingsProvider);
  return FolderSource(settings.libraryFolders);
});

final tagReaderProvider = Provider<TagReader>((ref) => AudioMetadataTagReader());

final libraryScannerProvider = Provider<LibraryScanner>((ref) => LibraryScanner(
      db: ref.watch(databaseProvider),
      source: ref.watch(librarySourceProvider),
      reader: ref.watch(tagReaderProvider),
    ));

/// A pasta das capas, dentro da pasta de dados do app.
Future<Directory> coverDirectory() async =>
    Directory('${(await getApplicationSupportDirectory()).path}${Platform.pathSeparator}covers');

final coverExtractorProvider =
    Provider<CoverExtractor>((ref) => DartCoverExtractor(folderImages: !Platform.isAndroid));

final coverStoreProvider = Provider<CoverStore>((ref) => CoverStore(
      db: ref.watch(databaseProvider),
      extractor: ref.watch(coverExtractorProvider),
      directory: coverDirectory,
    ));

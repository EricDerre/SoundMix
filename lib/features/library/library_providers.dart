// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/library/cover_store.dart';
import '../../core/library/library_scanner.dart';
import '../../core/platform/audio_permission.dart';
import '../../core/providers.dart';
import '../../core/text/sort_key.dart';

// ------------------------------------------------------------------ listas

/// Todas as faixas, em ordem de título. Reemite sozinho quando o banco muda
/// (inclusive durante a varredura, que grava em lotes).
final allTracksProvider = StreamProvider<List<Track>>((ref) => ref.watch(databaseProvider).allTracks().watch());

final albumsProvider = StreamProvider<List<AlbumListResult>>((ref) => ref.watch(databaseProvider).albumList().watch());

final artistsProvider = StreamProvider<List<ArtistListResult>>((ref) => ref.watch(databaseProvider).artistList().watch());

final foldersProvider = StreamProvider<List<FolderListResult>>((ref) => ref.watch(databaseProvider).folderList().watch());

final genresProvider = StreamProvider<List<GenreListResult>>((ref) => ref.watch(databaseProvider).genreList().watch());

final albumTracksProvider = StreamProvider.autoDispose.family<List<Track>, String>(
    (ref, albumKey) => ref.watch(databaseProvider).albumTracks(albumKey).watch());

final artistTracksProvider = StreamProvider.autoDispose.family<List<Track>, String>(
    (ref, sortArtist) => ref.watch(databaseProvider).artistTracks(sortArtist).watch());

final folderTracksProvider = StreamProvider.autoDispose.family<List<Track>, String>(
    (ref, folder) => ref.watch(databaseProvider).folderTracks(folder).watch());

final genreTracksProvider = StreamProvider.autoDispose.family<List<Track>, String>(
    (ref, genre) => ref.watch(databaseProvider).genreTracks(genre).watch());

// ------------------------------------------------------------------ capas

/// A pasta das capas no disco.
final coverDirPathProvider = FutureProvider<String>((ref) async => (await coverDirectory()).path);

/// Capas que existem: chave do álbum → caminho da miniatura pequena e da grande.
final coverFilesProvider = StreamProvider<Map<String, ({String small, String large})>>((ref) async* {
  final dir = await ref.watch(coverDirPathProvider.future);
  await for (final rows in ref.watch(databaseProvider).coverFiles().watch()) {
    yield {
      for (final r in rows)
        if (r.file != null)
          r.albumKey: (
            small: CoverStore.path(dir, r.file!, large: false),
            large: CoverStore.path(dir, r.file!, large: true),
          ),
    };
  }
});

// ------------------------------------------------------------------ busca

class SearchResults {
  const SearchResults({this.tracks = const [], this.albums = const [], this.artists = const []});

  final List<Track> tracks;
  final List<SearchAlbumsResult> albums;
  final List<SearchArtistsResult> artists;

  bool get isEmpty => tracks.isEmpty && albums.isEmpty && artists.isEmpty;
}

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query;
}

final searchQueryProvider = NotifierProvider<SearchQuery, String>(SearchQuery.new);

/// Faixas pelo FTS5 (sem acentos); álbuns e artistas pelas chaves de ordenação.
final searchResultsProvider = FutureProvider.autoDispose<SearchResults>((ref) async {
  final query = ref.watch(searchQueryProvider).trim();
  final fts = ftsQuery(query);
  if (fts.isEmpty) return const SearchResults();
  final db = ref.watch(databaseProvider);
  final pattern = likePattern(query);
  final (tracks, albums, artists) = await (
    db.searchTracks(fts, 200).get(),
    db.searchAlbums(pattern, 20).get(),
    db.searchArtists(pattern, 20).get(),
  ).wait;
  return SearchResults(tracks: tracks, albums: albums, artists: artists);
});

// ------------------------------------------------------------------ varredura

sealed class ScanState {
  const ScanState();
}

class ScanIdle extends ScanState {
  const ScanIdle([this.last, this.covers]);

  /// O resultado da última varredura, se houve uma.
  final ScanResult? last;
  final CoverScanResult? covers;
}

enum ScanPhase { tags, covers }

class ScanRunning extends ScanState {
  const ScanRunning(this.phase, this.done, this.total);

  final ScanPhase phase;
  final int done, total;
}

/// A pessoa não deu a permissão de ler as músicas (Android).
class ScanDenied extends ScanState {
  const ScanDenied();
}

class ScanFailed extends ScanState {
  const ScanFailed(this.message);

  final String message;
}

class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanIdle();

  /// Procura músicas novas, alteradas ou removidas. Pede a permissão se preciso.
  Future<void> scan() async {
    if (state is ScanRunning) return;
    if (!await AudioPermission.request()) {
      state = const ScanDenied();
      return;
    }
    await _run();
  }

  /// A varredura de quando o app abre: só roda se a permissão já foi dada,
  /// para não pedir nada antes de a pessoa mandar procurar.
  Future<void> scanIfAllowed() async {
    if (state is ScanRunning || !await AudioPermission.granted()) return;
    await _run();
  }

  /// Lê de novo as tags de todos os arquivos e procura todas as capas.
  Future<void> rescanAll() async {
    if (state is ScanRunning) return;
    if (!await AudioPermission.request()) {
      state = const ScanDenied();
      return;
    }
    await ref.read(coverStoreProvider).clear();
    await _run(force: true);
  }

  Future<void> _run({bool force = false}) async {
    void progress(ScanPhase phase, int done, int total) {
      if (ref.mounted) state = ScanRunning(phase, done, total);
    }

    progress(ScanPhase.tags, 0, 0);
    try {
      final result = await ref
          .read(libraryScannerProvider)
          .scan(force: force, onProgress: (d, t) => progress(ScanPhase.tags, d, t));
      final covers = await ref.read(coverStoreProvider).update(onProgress: (d, t) => progress(ScanPhase.covers, d, t));
      // Só números, nunca nomes de arquivos (dados pessoais).
      debugPrint('SoundMix: varredura ${result.found} arquivos, ${result.changed} lidos, '
          '${result.removed} removidos, ${result.tagFailures} com tag ilegível em ${result.elapsed.inMilliseconds} ms; '
          'capas ${covers.checked} álbuns, ${covers.found} achadas, ${covers.removed} apagadas em '
          '${covers.elapsed.inMilliseconds} ms');
      if (ref.mounted) state = ScanIdle(result, covers);
    } catch (e) {
      if (ref.mounted) state = ScanFailed('$e');
    }
  }
}

final scanControllerProvider = NotifierProvider<ScanController, ScanState>(ScanController.new);

// SPDX-License-Identifier: GPL-3.0-or-later
// As abas da biblioteca: Músicas, Álbuns, Artistas, Pastas e Gêneros.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import 'album_page.dart';
import 'cover_image.dart';
import 'library_providers.dart';
import 'track_list.dart';
import 'track_row.dart';

Widget _async<T>(AsyncValue<List<T>> value, Widget Function(List<T>) data) => value.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (list) => list.isEmpty ? const Center(child: Text('Nada aqui ainda.')) : data(list),
    );

/// Uma lista simples de linhas de 64 px, com barra de rolagem que dá para arrastar.
class _RowList extends StatefulWidget {
  const _RowList({required this.count, required this.builder});

  final int count;
  final Widget Function(BuildContext, int) builder;

  @override
  State<_RowList> createState() => _RowListState();
}

class _RowListState extends State<_RowList> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
        controller: _scroll,
        interactive: true,
        child: ListView.builder(
          controller: _scroll,
          itemExtent: trackRowHeight,
          itemCount: widget.count,
          itemBuilder: widget.builder,
        ),
      );
}

class SongsTab extends ConsumerWidget {
  const SongsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      _async(ref.watch(allTracksProvider), (list) => TrackList(tracks: list, queueName: 'Todas as músicas'));
}

class AlbumsTab extends ConsumerWidget {
  const AlbumsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _async(
        ref.watch(albumsProvider),
        (albums) => GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 180,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.74,
          ),
          itemCount: albums.length,
          itemBuilder: (context, i) => AlbumTile(album: albums[i]),
        ),
      );
}

class AlbumTile extends StatelessWidget {
  const AlbumTile({super.key, required this.album});

  final AlbumListResult album;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: const BorderRadius.all(Radius.circular(8)),
      onTap: () => openAlbum(context, album.albumKey, album.album ?? '', album.artist, album.year),
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AlbumArt(albumKey: album.albumKey, size: box.maxWidth, large: true),
            const SizedBox(height: 6),
            Text(album.album ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
            Text(
              album.artist ?? 'Vários artistas',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

void openAlbum(BuildContext context, String albumKey, String title, String? artist, int? year) => Navigator.of(context)
    .push(MaterialPageRoute<void>(builder: (_) => AlbumPage(albumKey: albumKey, title: title, artist: artist, year: year)));

void openArtist(BuildContext context, String sortArtist, String? name) => Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => TrackListPage(title: name ?? 'Artista desconhecido', tracks: artistTracksProvider(sortArtist))));

class ArtistsTab extends ConsumerWidget {
  const ArtistsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _async(
        ref.watch(artistsProvider),
        (artists) => _RowList(
          count: artists.length,
          builder: (context, i) {
            final a = artists[i];
            return InfoRow(
              leading: const RowIcon(Icons.person_outline),
              title: a.artist ?? 'Artista desconhecido',
              subtitle: '${countLabel(a.albums, 'álbum', 'álbuns')} · ${countLabel(a.tracks, 'música', 'músicas')}',
              onTap: () => openArtist(context, a.sortArtist, a.artist),
            );
          },
        ),
      );
}

class FoldersTab extends ConsumerWidget {
  const FoldersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _async(
        ref.watch(foldersProvider),
        (folders) => _RowList(
          count: folders.length,
          builder: (context, i) {
            final f = folders[i];
            final cut = f.folder.lastIndexOf(RegExp(r'[/\\]'));
            final name = cut < 0 ? f.folder : f.folder.substring(cut + 1);
            final parent = cut < 0 ? '' : f.folder.substring(0, cut);
            return InfoRow(
              leading: const RowIcon(Icons.folder_outlined),
              title: name.isEmpty ? f.folder : name,
              subtitle: '${countLabel(f.tracks, 'música', 'músicas')} · $parent',
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => TrackListPage(title: name, tracks: folderTracksProvider(f.folder)))),
            );
          },
        ),
      );
}

class GenresTab extends ConsumerWidget {
  const GenresTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _async(
        ref.watch(genresProvider),
        (genres) => _RowList(
          count: genres.length,
          builder: (context, i) {
            final g = genres[i];
            final name = g.genre.isEmpty ? 'Sem gênero' : g.genre;
            return InfoRow(
              leading: const RowIcon(Icons.category_outlined),
              title: name,
              subtitle: countLabel(g.tracks, 'música', 'músicas'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => TrackListPage(title: name, tracks: genreTracksProvider(g.genre)))),
            );
          },
        ),
      );
}

/// A miniatura pequena de um álbum para linhas (busca).
class AlbumRowCover extends StatelessWidget {
  const AlbumRowCover({super.key, required this.albumKey});

  final String albumKey;

  @override
  Widget build(BuildContext context) => AlbumArt(albumKey: albumKey, size: 44, radius: 0);
}

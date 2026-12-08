// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../player/player_controller.dart';
import 'library_providers.dart';
import 'library_tabs.dart';
import 'track_actions.dart';
import 'track_row.dart';

/// Busca na biblioteca enquanto digita, com ou sem acentos: álbuns, artistas
/// e músicas.
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(searchQueryProvider.notifier).set(''));
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final covers = ref.watch(coverFilesProvider).value ?? const {};
    final query = ref.watch(searchQueryProvider).trim();
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Músicas, álbuns, artistas', border: InputBorder.none),
          onChanged: (v) => ref.read(searchQueryProvider.notifier).set(v),
        ),
      ),
      body: switch (results) {
        AsyncData(:final value) when query.isNotEmpty && value.isEmpty =>
          const Center(child: Text('Nada encontrado.')),
        AsyncData(:final value) => CustomScrollView(
            slivers: [
              if (value.albums.isNotEmpty) ...[
                const _Section('Álbuns'),
                SliverFixedExtentList(
                  itemExtent: trackRowHeight,
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final a = value.albums[i];
                      return InfoRow(
                        leading: AlbumRowCover(albumKey: a.albumKey),
                        title: a.album ?? '',
                        subtitle: a.artist ?? 'Vários artistas',
                        onTap: () => openAlbum(context, a.albumKey, a.album ?? '', a.artist, a.year),
                      );
                    },
                    childCount: value.albums.length,
                  ),
                ),
              ],
              if (value.artists.isNotEmpty) ...[
                const _Section('Artistas'),
                SliverFixedExtentList(
                  itemExtent: trackRowHeight,
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final a = value.artists[i];
                      return InfoRow(
                        leading: const RowIcon(Icons.person_outline),
                        title: a.artist ?? '',
                        subtitle: countLabel(a.tracks, 'música', 'músicas'),
                        onTap: () => openArtist(context, a.sortArtist, a.artist),
                      );
                    },
                    childCount: value.artists.length,
                  ),
                ),
              ],
              if (value.tracks.isNotEmpty) ...[
                const _Section('Músicas'),
                SliverFixedExtentList(
                  itemExtent: trackRowHeight,
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => TrackRow(
                      track: value.tracks[i],
                      coverPath: covers[value.tracks[i].albumKey]?.small,
                      onTap: () => ref.read(playerProvider.notifier).playFrom(value.tracks, i, name: 'Busca: $query'),
                      onLongPress: () => showTrackActions(context, ref, value.tracks[i]),
                    ),
                    childCount: value.tracks.length,
                  ),
                ),
              ],
            ],
          ),
        AsyncError(:final error) => Center(child: Text('$error')),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
        ),
      );
}

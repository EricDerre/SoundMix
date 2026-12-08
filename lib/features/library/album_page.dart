// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'cover_image.dart';
import 'library_providers.dart';
import 'track_list.dart';

/// Um álbum: capa grande, nome, artista e as faixas na ordem do disco.
class AlbumPage extends ConsumerWidget {
  const AlbumPage({super.key, required this.albumKey, required this.title, this.artist, this.year});

  final String albumKey;
  final String title;

  /// Nulo = vários artistas.
  final String? artist;
  final int? year;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracks = ref.watch(albumTracksProvider(albumKey));
    final theme = Theme.of(context);
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AlbumArt(albumKey: albumKey, size: 160, large: true, radius: 12),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleLarge, maxLines: 3, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(artist ?? 'Vários artistas', style: theme.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (year != null) Text('$year', style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(),
      body: tracks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => TrackList(
          tracks: list,
          queueName: title,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, PlayAllBar(tracks: list, queueName: title)],
          ),
        ),
      ),
    );
  }
}

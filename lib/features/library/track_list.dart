// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../player/player_controller.dart';
import 'library_providers.dart';
import 'track_actions.dart';
import 'track_row.dart';

/// Lista de faixas com capa, destaque da que está tocando e um cabeçalho
/// opcional. Tocar uma faixa toca a lista a partir dela.
class TrackList extends ConsumerStatefulWidget {
  const TrackList({super.key, required this.tracks, required this.queueName, this.header});

  final List<Track> tracks;

  /// Nome da fila criada ao tocar daqui ("Todas as músicas", o álbum...).
  final String queueName;
  final Widget? header;

  @override
  ConsumerState<TrackList> createState() => _TrackListState();
}

class _TrackListState extends ConsumerState<TrackList> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracks = widget.tracks;
    final covers = ref.watch(coverFilesProvider).value ?? const {};
    final currentId = ref.watch(playerProvider.select((p) => p.current?.id));
    final header = widget.header;
    return Scrollbar(
      controller: _scroll,
      interactive: true,
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          if (header != null) SliverToBoxAdapter(child: header),
          SliverFixedExtentList(
            itemExtent: trackRowHeight,
            delegate: SliverChildBuilderDelegate(
              (context, i) => TrackRow(
                track: tracks[i],
                coverPath: covers[tracks[i].albumKey]?.small,
                selected: tracks[i].id == currentId,
                onTap: () => ref.read(playerProvider.notifier).playFrom(tracks, i, name: widget.queueName),
                onLongPress: () => showTrackActions(context, ref, tracks[i]),
              ),
              childCount: tracks.length,
            ),
          ),
        ],
      ),
    );
  }
}

/// Botões de tocar tudo, para o topo das páginas de álbum, artista etc.
class PlayAllBar extends ConsumerWidget {
  const PlayAllBar({super.key, required this.tracks, required this.queueName, this.info});

  final List<Track> tracks;
  final String queueName;
  final String? info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = tracks.fold<int>(0, (s, t) => s + (t.durationMs ?? 0));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              info ?? '${countLabel(tracks.length, 'música', 'músicas')} · ${formatDuration(Duration(milliseconds: total))}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          IconButton.outlined(
            tooltip: 'Tocar em ordem aleatória',
            icon: const Icon(Icons.shuffle),
            onPressed: tracks.isEmpty ? null : () => ref.read(playerProvider.notifier).playShuffled(tracks, name: queueName),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            icon: const Icon(Icons.play_arrow),
            label: const Text('Tocar'),
            onPressed: tracks.isEmpty ? null : () => ref.read(playerProvider.notifier).playFrom(tracks, 0, name: queueName),
          ),
        ],
      ),
    );
  }
}

/// Página com as faixas de um artista, pasta ou gênero.
class TrackListPage extends ConsumerWidget {
  const TrackListPage({super.key, required this.title, required this.tracks});

  final String title;
  final ProviderListenable<AsyncValue<List<Track>>> tracks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(tracks);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: value.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) => TrackList(tracks: list, queueName: title, header: PlayAllBar(tracks: list, queueName: title)),
      ),
    );
  }
}

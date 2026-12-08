// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../library/cover_image.dart';
import 'now_playing_page.dart';
import 'player_controller.dart';

/// Barra do que está tocando, embaixo de todas as telas. Some sem música.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    final track = player.current;
    if (track == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final controller = ref.read(playerProvider.notifier);
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      child: InkWell(
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const NowPlayingPage())),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Progress(duration: player.engine.duration),
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  AlbumArt(albumKey: track.albumKey, size: 44, radius: 6),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge,
                        ),
                        Text(
                          track.artist ?? 'Artista desconhecido',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Anterior',
                    icon: const Icon(Icons.skip_previous),
                    onPressed: controller.previous,
                  ),
                  IconButton.filledTonal(
                    tooltip: player.engine.playing ? 'Pausar' : 'Tocar',
                    icon: Icon(
                      player.engine.playing ? Icons.pause : Icons.play_arrow,
                    ),
                    onPressed: controller.togglePlay,
                  ),
                  IconButton(
                    tooltip: 'Próxima',
                    icon: const Icon(Icons.skip_next),
                    onPressed: controller.next,
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Só esta barrinha ouve a posição, então só ela é redesenhada a cada atualização.
class _Progress extends ConsumerWidget {
  const _Progress({required this.duration});

  final Duration duration;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final total = duration.inMilliseconds;
    return LinearProgressIndicator(
      minHeight: 2,
      value: total <= 0 ? 0 : (position.inMilliseconds / total).clamp(0.0, 1.0),
    );
  }
}

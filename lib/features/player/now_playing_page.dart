// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/playback/queue_player.dart';
import '../library/cover_image.dart';
import '../library/track_row.dart';
import 'player_controller.dart';
import 'queue_page.dart';

/// A tela do player: capa grande, nome, barra de tempo e os controles.
/// Os layouts e o visualizador entram na etapa 8 (aparência).
class NowPlayingPage extends ConsumerWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerProvider);
    final track = player.current;
    final controller = ref.read(playerProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Fechar',
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(player.queue.name.isEmpty ? 'Tocando agora' : player.queue.name, style: theme.textTheme.titleSmall),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Fila',
            icon: const Icon(Icons.queue_music),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const QueuePage())),
          ),
        ],
      ),
      body: track == null
          ? const Center(child: Text('Nada tocando.'))
          : LayoutBuilder(
              builder: (context, box) {
                final side = min(box.maxWidth - 48, box.maxHeight * 0.5).clamp(120.0, 520.0);
                final cover = player.cover;
                return Column(
                  children: [
                    const Spacer(),
                    SizedBox.square(
                      dimension: side,
                      child: cover != null
                          ? ClipRRect(
                              borderRadius: const BorderRadius.all(Radius.circular(16)),
                              child: Image.memory(
                                cover,
                                fit: BoxFit.cover,
                                gaplessPlayback: true,
                                cacheWidth: (side * MediaQuery.devicePixelRatioOf(context)).round(),
                                errorBuilder: (_, _, _) => AlbumArt(albumKey: track.albumKey, size: side, large: true, radius: 16),
                              ),
                            )
                          : AlbumArt(albumKey: track.albumKey, size: side, large: true, radius: 16),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Text(track.title,
                              style: theme.textTheme.titleLarge, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text(
                            [track.artist ?? 'Artista desconhecido', ?track.album].join(' · '),
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _SeekBar(duration: player.engine.duration),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          tooltip: switch (player.queue.repeat) {
                            QueueRepeat.off => 'Repetir: desligado',
                            QueueRepeat.all => 'Repetir: a fila',
                            QueueRepeat.one => 'Repetir: esta música',
                          },
                          isSelected: player.queue.repeat != QueueRepeat.off,
                          icon: Icon(player.queue.repeat == QueueRepeat.one ? Icons.repeat_one : Icons.repeat),
                          onPressed: controller.cycleRepeat,
                        ),
                        IconButton(
                          tooltip: 'Anterior',
                          iconSize: 36,
                          icon: const Icon(Icons.skip_previous),
                          onPressed: controller.previous,
                        ),
                        IconButton.filled(
                          tooltip: player.engine.playing ? 'Pausar' : 'Tocar',
                          iconSize: 48,
                          icon: Icon(player.engine.playing ? Icons.pause : Icons.play_arrow),
                          onPressed: controller.togglePlay,
                        ),
                        IconButton(
                          tooltip: 'Próxima',
                          iconSize: 36,
                          icon: const Icon(Icons.skip_next),
                          onPressed: controller.next,
                        ),
                        IconButton(
                          tooltip: 'Embaralhar a fila',
                          icon: const Icon(Icons.shuffle),
                          onPressed: () {
                            controller.shuffle();
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fila embaralhada.')));
                          },
                        ),
                      ],
                    ),
                    const Spacer(),
                  ],
                );
              },
            ),
    );
  }
}

/// Barra de tempo: segue a posição e, ao arrastar, só pula quando solta.
class _SeekBar extends ConsumerStatefulWidget {
  const _SeekBar({required this.duration});

  final Duration duration;

  @override
  ConsumerState<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<_SeekBar> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final total = widget.duration.inMilliseconds.toDouble();
    final value = (_dragging ?? position.inMilliseconds.toDouble()).clamp(0.0, total <= 0 ? 0.0 : total);
    final style = Theme.of(context).textTheme.bodySmall;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          Slider(
            value: value,
            max: total <= 0 ? 1 : total,
            onChangeStart: total <= 0 ? null : (v) => setState(() => _dragging = v),
            onChanged: total <= 0 ? null : (v) => setState(() => _dragging = v),
            onChangeEnd: (v) {
              ref.read(playerProvider.notifier).seek(Duration(milliseconds: v.round()));
              setState(() => _dragging = null);
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatDuration(Duration(milliseconds: value.round())), style: style),
                Text(formatDuration(widget.duration), style: style),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

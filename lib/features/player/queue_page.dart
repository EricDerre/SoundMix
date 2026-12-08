// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/home_shell.dart';
import '../library/library_providers.dart';
import '../library/track_row.dart';
import 'player_controller.dart';

/// A fila atual (arrastar para reordenar, deslizar para tirar, tocar para
/// pular) e as outras filas guardadas, como no Musicolet.
class QueuePage extends ConsumerStatefulWidget {
  const QueuePage({super.key});

  @override
  ConsumerState<QueuePage> createState() => _QueuePageState();
}

class _QueuePageState extends ConsumerState<QueuePage> {
  final _scroll = ScrollController();

  /// A fila que estava à vista: quando ela muda, a página rola até a atual.
  int? _shownQueue;

  /// Põe a faixa atual à vista, duas linhas abaixo do topo.
  void _showCurrent() {
    if (!_scroll.hasClients) return;
    final index = ref.read(playerProvider).queue.index;
    final target = ((index - 2) * trackRowHeight).clamp(0.0, _scroll.position.maxScrollExtent);
    _scroll.jumpTo(target);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final queue = ref.watch(playerProvider.select((p) => p.queue));
    final queues = ref.watch(queuesProvider).value ?? const [];
    final covers = ref.watch(coverFilesProvider).value ?? const {};
    final controller = ref.read(playerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    if (queue.queueId != _shownQueue && queue.items.isNotEmpty) {
      _shownQueue = queue.queueId;
      WidgetsBinding.instance.addPostFrameCallback((_) => _showCurrent());
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(queue.items.isEmpty ? 'Fila' : 'Fila · ${countLabel(queue.items.length, 'música', 'músicas')}'),
        actions: [
          if (queue.items.isNotEmpty)
            IconButton(tooltip: 'Ir para a atual', icon: const Icon(Icons.my_location), onPressed: _showCurrent),
          IconButton(tooltip: 'Embaralhar', icon: const Icon(Icons.shuffle), onPressed: controller.shuffle),
          if (queue.queueId != null)
            IconButton(
              tooltip: 'Apagar esta fila',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Apagar esta fila?'),
                    content: const Text('As músicas continuam na biblioteca.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Apagar')),
                    ],
                  ),
                );
                if (ok == true) await controller.deleteQueue(queue.queueId!);
              },
            ),
          const SettingsButton(),
        ],
        bottom: queues.length < 2
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(56),
                child: SizedBox(
                  height: 56,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: queues.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final q = queues[i];
                      return ChoiceChip(
                        label: Text('${q.name.isEmpty ? 'Fila' : q.name} · ${q.size}'),
                        selected: q.id == queue.queueId,
                        onSelected: (_) => controller.switchQueue(q.id),
                      );
                    },
                  ),
                ),
              ),
      ),
      body: queue.items.isEmpty
          ? const Center(child: Text('A fila está vazia. Toque numa música da biblioteca.'))
          : ReorderableListView.builder(
              scrollController: _scroll,
              itemExtent: trackRowHeight,
              buildDefaultDragHandles: false,
              itemCount: queue.items.length,
              onReorderItem: controller.move, // o índice de destino já vem ajustado
              itemBuilder: (context, i) {
                final track = queue.items[i];
                final current = i == queue.index;
                return Dismissible(
                  key: ValueKey('$i:${track.id}'),
                  direction: DismissDirection.endToStart,
                  background: ColoredBox(
                    color: scheme.errorContainer,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(right: 24),
                        child: Icon(Icons.remove_circle_outline, color: scheme.onErrorContainer),
                      ),
                    ),
                  ),
                  onDismissed: (_) => controller.removeAt(i),
                  child: Row(
                    children: [
                      Expanded(
                        child: TrackRow(
                          track: track,
                          coverPath: covers[track.albumKey]?.small,
                          selected: current,
                          onTap: () => controller.jump(i),
                        ),
                      ),
                      ReorderableDragStartListener(
                        index: i,
                        child: const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.drag_handle)),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../player/player_controller.dart';
import 'library_providers.dart';
import 'track_row.dart';

/// Todas as músicas, em ordem de título. As abas de álbuns, artistas, pastas e
/// gêneros, as capas e a busca entram na etapa 3 da Fase 1.
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // Ao abrir, procura o que mudou desde a última vez (se a permissão já existe).
    Future.microtask(() => ref.read(scanControllerProvider.notifier).scanIfAllowed());
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracks = ref.watch(allTracksProvider);
    final scan = ref.watch(scanControllerProvider);
    final currentId = ref.watch(playerProvider.select((p) => p.current?.id));
    final scanning = scan is ScanRunning;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Músicas'),
        actions: [
          IconButton(
            tooltip: 'Procurar músicas',
            icon: const Icon(Icons.refresh),
            onPressed: scanning ? null : () => ref.read(scanControllerProvider.notifier).scan(),
          ),
        ],
        bottom: scan is ScanRunning
            ? PreferredSize(
                preferredSize: const Size.fromHeight(4),
                child: LinearProgressIndicator(value: scan.total == 0 ? null : scan.done / scan.total),
              )
            : null,
      ),
      body: tracks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Não foi possível abrir a biblioteca.\n$e', textAlign: TextAlign.center)),
        data: (list) {
          if (list.isEmpty) return _Empty(scan: scan);
          return Scrollbar(
            controller: _scroll,
            interactive: true,
            child: ListView.builder(
              controller: _scroll,
              itemExtent: trackRowHeight,
              itemCount: list.length,
              itemBuilder: (context, i) => TrackRow(
                track: list[i],
                selected: list[i].id == currentId,
                onTap: () => ref.read(playerProvider.notifier).playFrom(list, i),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Empty extends ConsumerWidget {
  const _Empty({required this.scan});

  final ScanState scan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = switch (scan) {
      ScanRunning(:final done, :final total) => total == 0 ? 'Procurando músicas…' : 'Lendo músicas: $done de $total',
      ScanDenied() => 'Sem a permissão de ler as músicas, a biblioteca fica vazia.',
      ScanFailed(:final message) => 'A busca falhou: $message',
      ScanIdle(:final last) when last != null => 'Nenhuma música encontrada.',
      ScanIdle() => 'Sua biblioteca ainda está vazia.',
    };
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.library_music_outlined, size: 64),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (scan is! ScanRunning)
              FilledButton.icon(
                icon: const Icon(Icons.search),
                label: const Text('Procurar músicas'),
                onPressed: () => ref.read(scanControllerProvider.notifier).scan(),
              ),
          ],
        ),
      ),
    );
  }
}

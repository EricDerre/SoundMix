// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/home_shell.dart';
import 'library_providers.dart';
import 'library_tabs.dart';
import 'search_page.dart';

const _tabs = ['Músicas', 'Álbuns', 'Artistas', 'Pastas', 'Gêneros'];

/// A biblioteca: abas de músicas, álbuns, artistas, pastas e gêneros, busca e
/// a varredura (sozinha ao abrir; com o botão, a qualquer hora).
class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  @override
  void initState() {
    super.initState();
    // Ao abrir, procura o que mudou desde a última vez (se a permissão já existe).
    Future.microtask(() => ref.read(scanControllerProvider.notifier).scanIfAllowed());
  }

  @override
  Widget build(BuildContext context) {
    final scan = ref.watch(scanControllerProvider);
    final empty = ref.watch(allTracksProvider.select((v) => v.value?.isEmpty ?? false));
    final progress = switch (scan) {
      ScanRunning(:final done, :final total) => LinearProgressIndicator(minHeight: 2, value: total == 0 ? null : done / total),
      _ => const SizedBox(height: 2),
    };
    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Biblioteca'),
          actions: [
            IconButton(
              tooltip: 'Buscar',
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SearchPage())),
            ),
            IconButton(
              tooltip: 'Procurar músicas',
              icon: const Icon(Icons.refresh),
              onPressed: scan is ScanRunning ? null : () => ref.read(scanControllerProvider.notifier).scan(),
            ),
            const SettingsButton(),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(kTextTabBarHeight + 2),
            child: Column(
              children: [
                TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [for (final t in _tabs) Tab(text: t)]),
                progress,
              ],
            ),
          ),
        ),
        body: empty
            ? _Empty(scan: scan)
            : const TabBarView(children: [SongsTab(), AlbumsTab(), ArtistsTab(), FoldersTab(), GenresTab()]),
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
      ScanRunning(phase: ScanPhase.tags, :final done, :final total) =>
        total == 0 ? 'Procurando músicas…' : 'Lendo músicas: $done de $total',
      ScanRunning() => 'Procurando capas…',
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

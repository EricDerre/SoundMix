// SPDX-License-Identifier: GPL-3.0-or-later
// Spike S8 — lista da biblioteca com Riverpod (sem geração de código) e a
// medição de quadros da rolagem.
import 'dart:async';
import 'dart:math';
import 'dart:ui' show FramePhase;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'db.dart';

/// O banco aberto no main(), entregue pelo ProviderScope.
final dbProvider = Provider<LibraryDb>((ref) => throw UnimplementedError('dbProvider sem banco'));

/// Todas as faixas em ordem de título. Reemite sozinho quando o banco muda.
final allTracksProvider =
    StreamProvider<List<Track>>((ref) => ref.watch(dbProvider).allTracks().watch());

/// O texto digitado na busca.
final queryProvider = NotifierProvider<QueryNotifier, String>(QueryNotifier.new);

class QueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;
}

/// Resultado da busca (FTS5) para o texto atual.
final searchProvider = FutureProvider<List<Track>>((ref) async {
  final query = ref.watch(queryProvider).trim();
  if (query.isEmpty) return const [];
  return ref.watch(dbProvider).searchTracks(ftsQuery(query), 200).get();
});

class S8App extends StatelessWidget {
  const S8App({super.key, this.bench, this.actions = const [], this.lightRows = false});

  final UiBench? bench;
  final List<(String, Future<void> Function())> actions;

  /// Linha leve (sem ListTile) em vez da linha padrão do Material.
  final bool lightRows;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SoundMix S8 — biblioteca',
        theme: ThemeData(colorSchemeSeed: Colors.teal, brightness: Brightness.dark, useMaterial3: true),
        home: LibraryPage(bench: bench, actions: actions, lightRows: lightRows),
      );
}

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key, this.bench, this.actions = const [], this.lightRows = false});

  final UiBench? bench;
  final List<(String, Future<void> Function())> actions;
  final bool lightRows;

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  final _scroll = ScrollController();
  var _benchStarted = false;
  var _busy = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searching = ref.watch(queryProvider).trim().isNotEmpty;
    final tracks = searching ? ref.watch(searchProvider) : ref.watch(allTracksProvider);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          decoration: const InputDecoration(hintText: 'Buscar (com ou sem acentos)', border: InputBorder.none),
          onChanged: (v) => ref.read(queryProvider.notifier).setQuery(v),
        ),
        actions: [
          if (_busy) const Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
          if (widget.actions.isNotEmpty && !_busy)
            PopupMenuButton<int>(
              onSelected: (i) async {
                setState(() => _busy = true);
                await widget.actions[i].$2();
                if (mounted) setState(() => _busy = false);
              },
              itemBuilder: (context) => [
                for (var i = 0; i < widget.actions.length; i++)
                  PopupMenuItem(value: i, child: Text(widget.actions[i].$1)),
              ],
            ),
        ],
      ),
      body: tracks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Erro: $e')),
        data: (list) {
          final bench = widget.bench;
          if (bench != null && !searching && !_benchStarted && list.isNotEmpty) {
            _benchStarted = true;
            bench.dataArrived(list.length);
            SchedulerBinding.instance.addPostFrameCallback((_) {
              bench.firstFrameDrawn();
              unawaited(bench.run(_scroll));
            });
          }
          return Scrollbar(
            controller: _scroll,
            interactive: true,
            child: ListView.builder(
              controller: _scroll,
              itemExtent: 64,
              itemCount: list.length,
              itemBuilder: widget.lightRows
                  ? (context, i) => LightTrackRow(list[i])
                  : (context, i) => TrackTile(list[i]),
            ),
          );
        },
      ),
    );
  }
}

class TrackTile extends StatelessWidget {
  const TrackTile(this.track, {super.key});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final d = Duration(milliseconds: track.durationMs ?? 0);
    return ListTile(
      leading: CircleAvatar(
        child: Text(track.title.isEmpty ? '?' : String.fromCharCode(track.title.runes.first).toUpperCase()),
      ),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${track.artist ?? 'Artista desconhecido'} · ${track.album ?? 'Álbum desconhecido'}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text('${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}'),
    );
  }
}

/// A mesma linha, sem ListTile: um quadrado no lugar da capa, dois textos e a duração.
class LightTrackRow extends StatelessWidget {
  const LightTrackRow(this.track, {super.key});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final d = Duration(milliseconds: track.durationMs ?? 0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 40,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: const BorderRadius.all(Radius.circular(6)),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(track.title,
                    maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge),
                Text(
                  '${track.artist ?? 'Artista desconhecido'} · ${track.album ?? 'Álbum desconhecido'}',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text('${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Mede a carga da lista e os quadros de uma rolagem contínua (10 s até o fim)
/// e de 40 saltos (como arrastar a barra de rolagem). Com [touchSeconds], só
/// registra os quadros por esse tempo, enquanto o adb rola a lista com toques.
class UiBench {
  UiBench({required this.appStart, required this.onDone, this.touchSeconds, this.log});

  final Stopwatch appStart;
  final void Function(Map<String, Object?> results) onDone;
  final int? touchSeconds;
  final void Function(String)? log;
  double? _dataMs, _firstFrameMs;
  var _rows = 0;

  void dataArrived(int rows) {
    _rows = rows;
    _dataMs = appStart.elapsedMicroseconds / 1000;
  }

  void firstFrameDrawn() => _firstFrameMs = appStart.elapsedMicroseconds / 1000;

  Future<List<FrameTiming>> _collect(Future<void> Function() body) async {
    final timings = <FrameTiming>[];
    void add(List<FrameTiming> t) => timings.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(add);
    await body();
    // Os tempos chegam em lotes (a cada ~100 ms fora do modo debug).
    await Future<void>.delayed(const Duration(milliseconds: 400));
    SchedulerBinding.instance.removeTimingsCallback(add);
    return timings;
  }

  Future<void> run(ScrollController c) async {
    final refresh = SchedulerBinding.instance.platformDispatcher.displays.first.refreshRate;
    final seconds = touchSeconds;
    if (seconds != null) {
      await Future<void>.delayed(const Duration(seconds: 1));
      log?.call('medindo por $seconds s');
      final touch = await _collect(() => Future<void>.delayed(Duration(seconds: seconds)));
      onDone({
        'rows': _rows,
        'dataMs': _dataMs,
        'firstFrameMs': _firstFrameMs,
        'refreshRate': refresh,
        'touch': summarizeFrames(touch, refresh),
      });
      return;
    }
    await Future<void>.delayed(const Duration(seconds: 2));
    final scroll = await _collect(() => c.animateTo(c.position.maxScrollExtent,
        duration: const Duration(seconds: 10), curve: Curves.linear));
    final r = Random(7);
    final jumps = await _collect(() async {
      for (var i = 0; i < 40; i++) {
        c.jumpTo(r.nextDouble() * c.position.maxScrollExtent);
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    });
    onDone({
      'rows': _rows,
      'dataMs': _dataMs,
      'firstFrameMs': _firstFrameMs,
      'refreshRate': refresh,
      'scroll': summarizeFrames(scroll, refresh),
      'jumps': summarizeFrames(jumps, refresh),
    });
  }
}

Map<String, Object?> summarizeFrames(List<FrameTiming> t, double refreshRate) {
  if (t.isEmpty) return {'frames': 0};
  List<double> sorted(Duration Function(FrameTiming) f) =>
      t.map((x) => f(x).inMicroseconds / 1000).toList()..sort();
  double p(List<double> v, double q) => (v[min(v.length - 1, (q * v.length).floor())] * 100).round() / 100;
  final build = sorted((x) => x.buildDuration);
  final raster = sorted((x) => x.rasterDuration);
  final budget = 1000 / refreshRate;
  bool slow(FrameTiming x, double limit) =>
      x.buildDuration.inMicroseconds / 1000 > limit || x.rasterDuration.inMicroseconds / 1000 > limit;
  // Quadros perdidos de verdade: o intervalo entre o início de quadros seguidos.
  // A 60 Hz, sem perdas, é ~16,7 ms; um quadro perdido vira ~33 ms. Intervalos
  // acima de 200 ms são pausas entre gestos (sem animação), não perdas.
  final starts = t.map((x) => x.timestampInMicroseconds(FramePhase.vsyncStart)).toList()..sort();
  var moving = 0, movingUs = 0, dropped = 0;
  for (var i = 1; i < starts.length; i++) {
    final gap = starts[i] - starts[i - 1];
    if (gap > 200000) continue;
    moving++;
    movingUs += gap;
    dropped += max(0, (gap / 1000 / budget).round() - 1);
  }
  return {
    'frames': t.length,
    'budgetMs': (budget * 100).round() / 100,
    'fpsWhileMoving': movingUs == 0 ? 0 : (moving / (movingUs / 1e6) * 10).round() / 10,
    'droppedFrames': dropped,
    'droppedPct': moving == 0 ? 0 : (dropped / (moving + dropped) * 1000).round() / 10,
    'buildP50': p(build, .5),
    'buildP90': p(build, .9),
    'buildP99': p(build, .99),
    'buildMax': build.last,
    'rasterP50': p(raster, .5),
    'rasterP90': p(raster, .9),
    'rasterP99': p(raster, .99),
    'rasterMax': raster.last,
    'overBudget': t.where((x) => slow(x, budget)).length,
    'over16ms': t.where((x) => slow(x, 16.7)).length,
  };
}

// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_engine.dart';
import '../../core/db/app_database.dart';
import '../../core/providers.dart';

class PlayerState {
  const PlayerState({this.queue = const [], this.engine = const EngineState()});

  /// A fila entregue ao motor.
  final List<Track> queue;
  final EngineState engine;

  Track? get current => engine.index >= 0 && engine.index < queue.length ? queue[engine.index] : null;
}

/// Liga a fila do app ao motor de áudio. A fila de verdade, estilo Musicolet
/// (várias filas, salvar e retomar), vem na etapa 4 da Fase 1.
class PlayerController extends Notifier<PlayerState> {
  /// Por ora o motor recebe no máximo esta quantidade de faixas em volta da escolhida.
  static const maxQueue = 500;

  @override
  PlayerState build() {
    final engine = ref.watch(audioEngineProvider);
    final sub = engine.states.listen((s) => state = PlayerState(queue: state.queue, engine: s));
    ref.onDispose(sub.cancel);
    return PlayerState(engine: engine.state);
  }

  AudioEngine get _engine => ref.read(audioEngineProvider);

  /// Toca [tracks] a partir de [index].
  Future<void> playFrom(List<Track> tracks, int index) async {
    final from = max(0, min(index - maxQueue ~/ 5, tracks.length - maxQueue));
    final queue = tracks.sublist(from, min(tracks.length, from + maxQueue));
    state = PlayerState(queue: queue, engine: state.engine);
    await _engine.openQueue(
      [for (final t in queue) EngineTrack(path: t.path, title: t.title, artist: t.artist, album: t.album)],
      start: index - from,
    );
  }

  Future<void> togglePlay() => _engine.togglePlay();

  Future<void> next() => _engine.next();

  Future<void> previous() => _engine.previous();

  Future<void> seek(Duration position) => _engine.seek(position);
}

final playerProvider = NotifierProvider<PlayerController, PlayerState>(PlayerController.new);

/// Se o app está na tela. Com o app em segundo plano ou a tela apagada, ninguém
/// precisa da posição (bateria, Fase 1 etapa 5).
class AppVisible extends Notifier<bool> {
  @override
  bool build() {
    final listener = AppLifecycleListener(onStateChange: (s) => state = s == AppLifecycleState.resumed);
    ref.onDispose(listener.dispose);
    final now = WidgetsBinding.instance.lifecycleState;
    return now == null || now == AppLifecycleState.resumed;
  }
}

final appVisibleProvider = NotifierProvider<AppVisible, bool>(AppVisible.new);

/// Posição da faixa atual, só enquanto alguma tela mostra o progresso e o app
/// está visível. (O `mpv_audio_kit` ainda manda a posição por conta própria até
/// 30 vezes por segundo; desligar isso é a etapa 5.)
final positionProvider = StreamProvider.autoDispose<Duration>((ref) {
  if (!ref.watch(appVisibleProvider)) return const Stream.empty();
  return ref.watch(audioEngineProvider).position;
});

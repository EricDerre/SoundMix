// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/audio/audio_engine.dart';
import '../../core/db/app_database.dart';
import '../../core/playback/queue_player.dart';
import '../../core/providers.dart';

class PlayerState {
  const PlayerState({this.queue = const QueueState(), this.engine = const EngineState(), this.cover});

  final QueueState queue;
  final EngineState engine;

  /// A capa embutida na faixa atual, como está no arquivo (melhor que a
  /// miniatura do cache para a tela do player).
  final Uint8List? cover;

  Track? get current => queue.current;

  PlayerState copyWith({QueueState? queue, EngineState? engine, Uint8List? Function()? cover}) => PlayerState(
        queue: queue ?? this.queue,
        engine: engine ?? this.engine,
        cover: cover == null ? this.cover : cover(),
      );
}

/// As telas falam com a fila ([QueuePlayer]) por aqui.
class PlayerController extends Notifier<PlayerState> {
  @override
  PlayerState build() {
    final qp = ref.watch(queuePlayerProvider);
    final engine = ref.watch(audioEngineProvider);
    final subs = [
      qp.states.listen((q) => state = state.copyWith(queue: q)),
      engine.states.listen((e) => state = state.copyWith(engine: e)),
      engine.coverArt.listen((c) => state = state.copyWith(cover: () => c)),
    ];
    // Saindo da tela, guarda o ponto da música (o processo pode morrer depois).
    final life = AppLifecycleListener(onHide: qp.savePosition);
    ref.onDispose(() {
      life.dispose();
      for (final s in subs) {
        s.cancel();
      }
    });
    return PlayerState(queue: qp.state, engine: engine.state);
  }

  QueuePlayer get _qp => ref.read(queuePlayerProvider);

  /// Toca [tracks] a partir de [index], numa fila nova chamada [name].
  Future<void> playFrom(List<Track> tracks, int index, {String name = ''}) =>
      _qp.playList(tracks, start: index, name: name);

  Future<void> playShuffled(List<Track> tracks, {String name = ''}) => _qp.playList(tracks, name: name, shuffle: true);

  Future<void> togglePlay() => _qp.togglePlay();

  Future<void> next() => _qp.next();

  Future<void> previous() => _qp.previous();

  Future<void> seek(Duration position) => _qp.seek(position);

  Future<void> jump(int index) => _qp.jump(index);

  /// Desligado → repetir tudo → repetir uma → desligado.
  Future<void> cycleRepeat() => _qp.setRepeat(switch (state.queue.repeat) {
        QueueRepeat.off => QueueRepeat.all,
        QueueRepeat.all => QueueRepeat.one,
        QueueRepeat.one => QueueRepeat.off,
      });

  Future<void> shuffle() => _qp.shuffle();

  Future<void> playNext(Track track) => _qp.playNext(track);

  Future<void> enqueue(Track track) => _qp.enqueue(track);

  Future<void> removeAt(int index) => _qp.removeAt(index);

  Future<void> move(int from, int to) => _qp.move(from, to);

  Future<void> switchQueue(int queueId) => _qp.switchQueue(queueId);

  Future<void> deleteQueue(int queueId) => _qp.deleteQueue(queueId);
}

final playerProvider = NotifierProvider<PlayerController, PlayerState>(PlayerController.new);

/// As filas guardadas, da usada por último para a mais antiga.
final queuesProvider = StreamProvider<List<QueueListResult>>((ref) => ref.watch(databaseProvider).queueList().watch());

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

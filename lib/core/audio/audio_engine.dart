// SPDX-License-Identifier: GPL-3.0-or-later

/// Uma faixa entregue ao motor de áudio.
class EngineTrack {
  const EngineTrack({required this.path, this.title, this.artist, this.album});

  final String path;

  /// Reserva para os controles do sistema quando o arquivo não tem tags.
  final String? title, artist, album;
}

/// O estado do motor, sem a posição: ela muda muitas vezes por segundo e tem
/// um fluxo próprio, que só deve ser ouvido enquanto aparece na tela.
class EngineState {
  const EngineState({
    this.playing = false,
    this.index = -1,
    this.length = 0,
    this.duration = Duration.zero,
    this.completed = false,
  });

  final bool playing;

  /// Posição da faixa atual na fila entregue ao motor (-1 = nada carregado).
  final int index;

  /// Tamanho da fila entregue ao motor.
  final int length;

  /// Duração da faixa atual.
  final Duration duration;

  /// A fila tocou até o fim.
  final bool completed;

  EngineState copyWith({bool? playing, int? index, int? length, Duration? duration, bool? completed}) => EngineState(
        playing: playing ?? this.playing,
        index: index ?? this.index,
        length: length ?? this.length,
        duration: duration ?? this.duration,
        completed: completed ?? this.completed,
      );

  @override
  bool operator ==(Object other) =>
      other is EngineState &&
      other.playing == playing &&
      other.index == index &&
      other.length == length &&
      other.duration == duration &&
      other.completed == completed;

  @override
  int get hashCode => Object.hash(playing, index, length, duration, completed);
}

/// O motor de reprodução (ADR 0002: `mpv_audio_kit`). As telas só conhecem esta
/// interface: trocar de motor não pode exigir mexer nelas.
abstract interface class AudioEngine {
  EngineState get state;

  /// Emite a cada mudança de [state].
  Stream<EngineState> get states;

  /// Posição na faixa atual. Ouça só enquanto ela aparece na tela (bateria).
  Stream<Duration> get position;

  /// Troca a fila do motor e começa por [start].
  Future<void> openQueue(List<EngineTrack> tracks, {int start = 0, bool play = true});

  Future<void> play();

  Future<void> pause();

  Future<void> togglePlay();

  Future<void> next();

  Future<void> previous();

  Future<void> jump(int index);

  Future<void> seek(Duration position);

  Future<void> dispose();
}

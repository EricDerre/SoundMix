// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:typed_data';

/// Uma faixa entregue ao motor de áudio.
class EngineTrack {
  const EngineTrack({required this.path, this.title, this.artist, this.album});

  final String path;

  /// Reserva para os controles do sistema quando o arquivo não tem tags.
  final String? title, artist, album;

  /// Como a faixa é identificada na lista do motor.
  String get uri => uriOf(path);

  static String uriOf(String path) => Uri.file(path).toString();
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
    this.currentUri,
  });

  /// Tocando ou prestes a tocar (a intenção de tocar, que não pisca enquanto
  /// a faixa carrega).
  final bool playing;

  /// Posição da faixa atual na lista do motor (-1 = nada carregado).
  final int index;

  /// Tamanho da lista do motor.
  final int length;

  /// Duração da faixa atual.
  final Duration duration;

  /// A lista do motor tocou até o fim.
  final bool completed;

  /// A faixa atual, como em [EngineTrack.uri] (null = nada carregado).
  final String? currentUri;

  EngineState copyWith({
    bool? playing,
    int? index,
    int? length,
    Duration? duration,
    bool? completed,
    String? Function()? currentUri,
  }) =>
      EngineState(
        playing: playing ?? this.playing,
        index: index ?? this.index,
        length: length ?? this.length,
        duration: duration ?? this.duration,
        completed: completed ?? this.completed,
        currentUri: currentUri == null ? this.currentUri : currentUri(),
      );

  @override
  bool operator ==(Object other) =>
      other is EngineState &&
      other.playing == playing &&
      other.index == index &&
      other.length == length &&
      other.duration == duration &&
      other.completed == completed &&
      other.currentUri == currentUri;

  @override
  int get hashCode => Object.hash(playing, index, length, duration, completed, currentUri);
}

/// Pedidos dos controles do sistema (notificação, tela de bloqueio, fone,
/// SMTC) que o app aplica na própria fila. Tocar, pausar e avançar dentro da
/// música o motor aplica sozinho.
enum RemoteCommand { next, previous }

/// O motor de reprodução (ADR 0002: `mpv_audio_kit`). As telas só conhecem esta
/// interface: trocar de motor não pode exigir mexer nelas.
///
/// A fila de verdade fica no app; o motor recebe só uma janela pequena dela
/// (anterior, atual e próxima), o bastante para o gapless e para os botões do
/// sistema, e serve para filas de qualquer tamanho.
abstract interface class AudioEngine {
  EngineState get state;

  /// Emite a cada mudança de [state].
  Stream<EngineState> get states;

  /// Posição na faixa atual. Ouça só enquanto ela aparece na tela (bateria).
  Stream<Duration> get position;

  /// A posição agora, sem ouvir o fluxo (para salvar o ponto da fila).
  Duration get positionNow;

  /// A capa embutida no arquivo atual, como está no arquivo (null = sem capa).
  Stream<Uint8List?> get coverArt;

  Stream<RemoteCommand> get remoteCommands;

  /// Troca a lista do motor por [tracks] e começa por [index], em [start].
  Future<void> open(List<EngineTrack> tracks, {int index = 0, bool play = true, Duration start = Duration.zero});

  Future<void> append(EngineTrack track);

  Future<void> insert(int index, EngineTrack track);

  Future<void> removeAt(int index);

  Future<void> replaceAt(int index, EngineTrack track);

  /// Para e esvazia a lista do motor.
  Future<void> stop();

  Future<void> play();

  Future<void> pause();

  Future<void> togglePlay();

  /// Vai para a próxima faixa da lista do motor (false = não havia).
  Future<bool> next();

  /// Vai para a faixa anterior da lista do motor (false = não havia).
  Future<bool> previous();

  Future<void> seek(Duration position);

  /// Repete a faixa atual sem fim.
  Future<void> setRepeatOne(bool on);

  /// Ganho fixo em dB (nivelamento de volume). 0 = sem ganho.
  Future<void> setGain(double db);

  Future<void> dispose();
}

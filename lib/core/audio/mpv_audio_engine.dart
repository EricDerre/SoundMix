// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';

import 'audio_engine.dart';

/// [AudioEngine] com o `mpv_audio_kit` (ADR 0002). Também cuida dos controles
/// do sistema: a notificação e a tela de bloqueio no Android, o SMTC no Windows.
class MpvAudioEngine implements AudioEngine {
  MpvAudioEngine._(this._player);

  /// Cria e configura o motor. Chame [MpvAudioKit.ensureInitialized] antes, no
  /// isolate principal: a sessão de mídia só funciona nele. [audioDriver] troca
  /// a saída de áudio (nos testes, `null` toca em tempo real sem som).
  static Future<MpvAudioEngine> create({
    String? audioDriver,
    Duration audioBuffer = defaultAudioBuffer,
    String? audioFormat,
  }) async {
    final player = Player(configuration: const PlayerConfiguration(resumePlayback: false));
    await player.initialized;
    final engine = MpvAudioEngine._(player);
    if (audioFormat != null) await player.setRawProperty('audio-format', audioFormat);
    await engine._configure(audioDriver, audioBuffer);
    return engine;
  }

  /// Quanto áudio o mpv decodifica adiantado. Mais buffer = o mpv acorda menos
  /// vezes por segundo (bateria), mas uma mudança de EQ demora mais a soar.
  static const defaultAudioBuffer = Duration(milliseconds: 200);

  final Player _player;

  /// O ganho que o mpv aplica agora, em dB (testes e diagnóstico).
  Future<double?> gainNow() async => double.tryParse(await _player.getRawProperty('volume-gain') ?? '');

  final _states = StreamController<EngineState>.broadcast();
  final _subs = <StreamSubscription<Object?>>[];
  EngineState _state = const EngineState();

  Future<void> _configure(String? audioDriver, Duration audioBuffer) async {
    if (audioDriver != null) {
      await _player.setAudioDriver(audioDriver);
    } else if (Platform.isAndroid) {
      // ADR 0002: AAudio em economia de energia, o caminho "deep buffer" do
      // sistema (o mesmo do Musicolet). Precisa vir antes da escolha da saída.
      await _player.setRawProperty('aaudio-performance-mode', 'power-saving');
      await _player.setAudioDriver('aaudio');
    }
    await _player.setAudioBuffer(audioBuffer);
    await _player.setGapless(Gapless.weak);
    // A sessão de mídia mantém o app tocando em segundo plano (serviço em
    // primeiro plano no Android) e mostra os controles do sistema. Próxima e
    // anterior só viram comandos: quem decide é a fila do app.
    await _player.setMediaSession(const MediaSession(appName: 'SoundMix', autoApplyPlaylistNavigation: false));
    _subs.addAll([
      // A intenção de tocar (não pisca enquanto a faixa carrega): é o que o
      // botão de tocar/pausar mostra.
      _player.stream.playWhenReady.listen((v) => _emit(_state.copyWith(playing: v))),
      _player.stream.playlist.listen((p) => _emit(_state.copyWith(
            index: p.index,
            length: p.items.length,
            currentUri: () => p.current?.uri,
          ))),
      _player.stream.duration.listen((d) => _emit(_state.copyWith(duration: d))),
      _player.stream.completed.listen((c) => _emit(_state.copyWith(completed: c))),
      _player.stream.error.listen(_printError),
    ]);
  }

  /// Erros de log por faixa que vão para o console; o resto só é contado.
  static const _logErrorsPerTrack = 3;
  int _logErrors = 0;
  Object? _logErrorsTrack;

  /// Um arquivo estragado gera um erro de log por quadro de áudio (milhares
  /// por música), e o log do FFmpeg de todos os players chega a este, o
  /// primeiro criado: inclusive o do player que mede a loudness. Imprimir
  /// tudo custou ~180 mil linhas e meia hora de console num teste no celular.
  void _printError(PlayerError e) {
    if (e is LogError) {
      final track = _state.currentUri;
      if (track != _logErrorsTrack) {
        _logErrorsTrack = track;
        _logErrors = 0;
      }
      if (++_logErrors > _logErrorsPerTrack) {
        if (_logErrors == _logErrorsPerTrack + 1) debugPrint('mpv: mais erros de log nesta faixa; não serão mostrados');
        return;
      }
    }
    debugPrint('mpv: $e');
  }

  void _emit(EngineState next) {
    if (next == _state) return;
    _state = next;
    _states.add(next);
  }

  Media _media(EngineTrack t, {Duration? start}) => Media(t.uri, start: start, extras: {
        if (t.title != null) 'title': t.title,
        if (t.artist != null) 'artist': t.artist,
        if (t.album != null) 'album': t.album,
      });

  @override
  EngineState get state => _state;

  @override
  Stream<EngineState> get states => _states.stream;

  @override
  Stream<Duration> get position => _player.stream.position;

  @override
  Duration get positionNow => _player.state.playback.position;

  @override
  Stream<Uint8List?> get coverArt => _player.stream.coverArt.map((c) => c?.bytes);

  @override
  Stream<RemoteCommand> get remoteCommands => _player.stream.mediaSessionCommands
      .map((c) => switch (c) {
            MediaSessionCommandNext() => RemoteCommand.next,
            MediaSessionCommandPrevious() => RemoteCommand.previous,
            _ => null,
          })
      .where((c) => c != null)
      .cast<RemoteCommand>();

  @override
  Future<void> open(List<EngineTrack> tracks, {int index = 0, bool play = true, Duration start = Duration.zero}) =>
      _player.openAll(
        [
          for (var i = 0; i < tracks.length; i++)
            _media(tracks[i], start: i == index && start > Duration.zero ? start : null),
        ],
        play: play,
        index: index,
      );

  @override
  Future<void> append(EngineTrack track) => _player.add(_media(track));

  @override
  Future<void> insert(int index, EngineTrack track) => _player.insert(index, _media(track));

  @override
  Future<void> removeAt(int index) => _player.remove(index);

  @override
  Future<void> replaceAt(int index, EngineTrack track) => _player.replace(index, _media(track));

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> togglePlay() => _state.playing ? _player.pause() : _player.play();

  @override
  Future<bool> next() => _player.next();

  @override
  Future<bool> previous() => _player.previous();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setRepeatOne(bool on) => _player.setLoop(on ? Loop.file : Loop.off);

  @override
  Future<void> setGain(double db) => _player.setVolumeGain(db);

  @override
  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await _states.close();
    await _player.dispose();
  }
}

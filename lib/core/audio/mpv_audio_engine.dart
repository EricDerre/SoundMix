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
  static Future<MpvAudioEngine> create({String? audioDriver}) async {
    final player = Player(configuration: const PlayerConfiguration(resumePlayback: false));
    await player.initialized;
    final engine = MpvAudioEngine._(player);
    await engine._configure(audioDriver);
    return engine;
  }

  final Player _player;
  final _states = StreamController<EngineState>.broadcast();
  final _subs = <StreamSubscription<Object?>>[];
  EngineState _state = const EngineState();

  Future<void> _configure(String? audioDriver) async {
    if (audioDriver != null) {
      await _player.setAudioDriver(audioDriver);
    } else if (Platform.isAndroid) {
      // ADR 0002: AAudio em economia de energia, o caminho "deep buffer" do
      // sistema (o mesmo do Musicolet). Precisa vir antes da escolha da saída.
      await _player.setRawProperty('aaudio-performance-mode', 'power-saving');
      await _player.setAudioDriver('aaudio');
    }
    await _player.setAudioBuffer(const Duration(milliseconds: 200));
    await _player.setGapless(Gapless.weak);
    // A sessão de mídia mantém o app tocando em segundo plano (serviço em
    // primeiro plano no Android) e mostra os controles do sistema.
    await _player.setMediaSession(const MediaSession(appName: 'SoundMix'));
    _subs.addAll([
      _player.stream.playing.listen((v) => _emit(_state.copyWith(playing: v))),
      _player.stream.playlist.listen((p) => _emit(_state.copyWith(index: p.index, length: p.items.length))),
      _player.stream.duration.listen((d) => _emit(_state.copyWith(duration: d))),
      _player.stream.completed.listen((c) => _emit(_state.copyWith(completed: c))),
      _player.stream.error.listen((e) => debugPrint('mpv: $e')),
    ]);
  }

  void _emit(EngineState next) {
    if (next == _state) return;
    _state = next;
    _states.add(next);
  }

  @override
  EngineState get state => _state;

  @override
  Stream<EngineState> get states => _states.stream;

  @override
  Stream<Duration> get position => _player.stream.position;

  @override
  Future<void> openQueue(List<EngineTrack> tracks, {int start = 0, bool play = true}) => _player.openAll(
        [
          for (final t in tracks)
            Media(Uri.file(t.path).toString(), extras: {
              if (t.title != null) 'title': t.title,
              if (t.artist != null) 'artist': t.artist,
              if (t.album != null) 'album': t.album,
            }),
        ],
        play: play,
        index: start,
      );

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> togglePlay() => _state.playing ? _player.pause() : _player.play();

  @override
  Future<void> next() => _player.next();

  @override
  Future<void> previous() => _player.previous();

  @override
  Future<void> jump(int index) => _player.jump(index);

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await _states.close();
    await _player.dispose();
  }
}

// SPDX-License-Identifier: GPL-3.0-or-later
// Spike S3 — motor media_kit (comparação).
// Uso: s3_media_kit.exe --mode=all|formats|gapless|eq|fft|cpu|smtc --out=arquivo.json
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:s3_harness/s3_harness.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final opts = parseS3Args(args);
  if (opts != null) {
    final adapter = MediaKitAdapter();
    await runS3(adapter, opts);
    await adapter.dispose();
    exit(0);
  }
  runApp(const MaterialApp(
    home: Scaffold(body: Center(child: Text('Use --mode=... para rodar os testes do S3.'))),
  ));
}

class MediaKitAdapter extends EngineAdapter {
  late final Player _p;
  final _errors = <String>[];
  Duration _duration = Duration.zero;
  int _index = 0;
  int _count = 0;

  NativePlayer get _np => _p.platform as NativePlayer;

  @override
  String get name => 'media_kit';

  @override
  List<String> get errors => _errors;

  @override
  Future<void> init() async {
    _p = Player();
    _p.stream.error.listen(_errors.add);
    _p.stream.duration.listen((d) => _duration = d);
    _p.stream.playlist.listen((pl) {
      _index = pl.index;
      _count = pl.medias.length;
    });
  }

  @override
  Future<void> setOutput(String driver, {String? pcmFile}) async {
    if (pcmFile != null) {
      await _np.setProperty('ao-pcm-file', pcmFile);
      await _np.setProperty('ao-pcm-waveheader', 'yes');
    }
    final muted = driver == 'device-muted';
    await _p.setVolume(muted ? 0 : 100);
    await _np.setProperty('ao', muted ? 'wasapi' : driver);
  }

  @override
  Future<void> setGapless(bool on) => _np.setProperty('gapless-audio', on ? 'yes' : 'no');

  Playlist _list(List<String> paths) => Playlist([for (final x in paths) Media(x)]);

  @override
  Future<void> start(List<String> paths) => _p.open(_list(paths), play: true);

  @override
  Future<void> playAndWait(List<String> paths, {required Duration timeout}) async {
    final done = Completer<void>();
    var started = false;
    final subs = <StreamSubscription<Object?>>[
      _p.stream.playing.listen((v) {
        if (v) started = true;
      }),
      _p.stream.position.listen((d) {
        if (d > Duration.zero) started = true;
      }),
      _p.stream.completed.listen((v) {
        if (!v) started = true;
        final last = _count == 0 || _index >= _count - 1;
        if (v && started && last && !done.isCompleted) done.complete();
      }),
    ];
    try {
      await _p.open(_list(paths), play: true);
      await done.future.timeout(timeout);
    } finally {
      for (final s in subs) {
        await s.cancel();
      }
    }
  }

  @override
  Stream<Duration> get positionStream => _p.stream.position;

  @override
  Duration get currentDuration => _duration;

  @override
  Future<void> stop() => _p.stop();

  // S3_EQ_MODE=cmd: instala o filtro uma vez com rótulo e depois muda só o
  // ganho com 'af-command' (sem reconstruir a cadeia). Padrão: reescreve 'af'.
  final bool _eqByCommand = Platform.environment['S3_EQ_MODE'] == 'cmd';
  bool _eqInstalled = false;

  @override
  Future<void> setEqGain(double db) async {
    if (!_eqByCommand) {
      await _np.setProperty('af', 'lavfi=[equalizer=f=100:t=q:w=1:g=$db]');
    } else if (!_eqInstalled) {
      await _np.setProperty('af', '@eq:lavfi=[equalizer=f=100:t=q:w=1:g=$db]');
      _eqInstalled = true;
    } else {
      await _np.command(['af-command', 'eq', 'g', '$db']);
    }
  }

  @override
  Future<void> clearEq() async {
    _eqInstalled = false;
    await _np.setProperty('af', '');
  }

  @override
  Future<void> dispose() => _p.dispose();
}

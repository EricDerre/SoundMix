// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'engine.dart';
import 'wav.dart';

class S3Options {
  S3Options({required this.mode, required this.media, required this.out});

  /// all | formats | gapless | eq | fft | cpu | smtc
  final String mode;
  final String media;

  /// Arquivo JSON de resultado (a pasta dele recebe também os WAVs e o log).
  final String out;
}

/// Lê `--mode=… --media=… --out=…`. Sem `--mode`, o app abre a interface.
S3Options? parseS3Args(List<String> args) {
  String? get(String k) {
    for (final a in args) {
      if (a.startsWith('--$k=')) return a.substring(k.length + 3);
    }
    return null;
  }

  final mode = get('mode');
  if (mode == null) return null;
  return S3Options(
    mode: mode,
    media: get('media') ?? devTmp('s3-media'),
    out: get('out') ?? devTmp('s3-result.json'),
  );
}

/// Caminho dentro de %USERPROFILE%\develop\tmp (pasta de mídia de teste, fora do git).
String devTmp(String name) => '${Platform.environment['USERPROFILE'] ?? '.'}\\develop\\tmp\\$name';

/// Roda os testes pedidos e grava o JSON em [S3Options.out].
Future<Map<String, Object?>> runS3(EngineAdapter e, S3Options o) async {
  final outDir = File(o.out).parent.path;
  final logSink = File('$outDir\\s3_${e.name}_${o.mode}.log').openWrite();
  void log(String m) => logSink.writeln('${DateTime.now().toIso8601String()} $m');

  final results = <String, Object?>{
    'engine': e.name,
    'mode': o.mode,
    'started': DateTime.now().toIso8601String(),
    'pid': pid,
  };
  final sw = Stopwatch()..start();
  try {
    await e.init();
    results['initMs'] = sw.elapsedMilliseconds;
    log('init ok em ${results['initMs']} ms');
    bool want(String m) => o.mode == 'all' || o.mode == m;
    if (want('formats')) results['formats'] = await _guard(() => testFormats(e, o.media, log));
    if (want('gapless')) results['gapless'] = await _guard(() => testGapless(e, o.media, outDir, log));
    if (want('eq')) results['eqLive'] = await _guard(() => testEqLive(e, o.media, outDir, log));
    if (want('fft')) results['fft'] = await _guard(() => testFft(e, o.media, log));
    if (o.mode == 'cpu') results['cpu'] = await _guard(() => testCpu(e, o.media, log));
    if (o.mode == 'smtc') results['smtc'] = await _guard(() => testSmtc(e, o.media, log));
  } catch (err, st) {
    results['fatal'] = '$err';
    log('FATAL $err\n$st');
  }
  results['errors'] = e.errors.take(40).toList();
  results['totalMs'] = sw.elapsedMilliseconds;
  File(o.out).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(results));
  log('resultado gravado em ${o.out}');
  await logSink.flush();
  await logSink.close();
  return results;
}

Future<Object?> _guard(Future<Object?> Function() f) async {
  try {
    return await f();
  } catch (err, st) {
    return {'exception': '$err', 'stack': st.toString().split('\n').take(6).join(' | ')};
  }
}

Future<void> _settle([int ms = 400]) => Future<void>.delayed(Duration(milliseconds: ms));

void _delete(String path) {
  try {
    File(path).deleteSync();
  } catch (_) {}
}

/// Abre cada formato com saída nula e mede o tempo até tocar 300 ms.
Future<List<Map<String, Object?>>> testFormats(
    EngineAdapter e, String media, void Function(String) log) async {
  const files = ['fade.opus', 'invincible.webm', 'fade.m4a', 'fade.flac', 'fade.mp3'];
  final out = <Map<String, Object?>>[];
  await e.setOutput('null');
  for (final f in files) {
    final r = <String, Object?>{'file': f};
    final before = e.errors.length;
    try {
      final sw = Stopwatch()..start();
      final reached = e.positionStream
          .firstWhere((d) => d >= const Duration(milliseconds: 300) && d < const Duration(seconds: 5))
          .timeout(const Duration(seconds: 15));
      await e.start(['$media\\formats\\$f']);
      await reached;
      r['ok'] = true;
      r['startupMs'] = sw.elapsedMilliseconds - 300;
      r['durationSec'] = e.currentDuration.inMilliseconds / 1000.0;
    } catch (err) {
      r['ok'] = false;
      r['error'] = '$err';
    }
    r['newErrors'] = e.errors.skip(before).take(3).toList();
    await e.stop();
    await _settle(200);
    out.add(r);
    log('formato $f -> $r');
  }
  return out;
}

/// Toca part1+part2 do seno com gapless ligado, grava a saída e procura
/// pausa ou salto na emenda.
Future<List<Map<String, Object?>>> testGapless(
    EngineAdapter e, String media, String outDir, void Function(String) log) async {
  const exts = ['wav', 'flac', 'opus', 'mp3', 'm4a'];
  final out = <Map<String, Object?>>[];
  for (final ext in exts) {
    final wavOut = '$outDir\\gapless_${e.name}_$ext.wav';
    _delete(wavOut);
    final r = <String, Object?>{'format': ext};
    try {
      await e.setOutput('pcm', pcmFile: wavOut);
      await e.setGapless(true);
      final sw = Stopwatch()..start();
      await e.playAndWait(
        ['$media\\gapless\\part1.$ext', '$media\\gapless\\part2.$ext'],
        timeout: const Duration(seconds: 40),
      );
      r['wallMs'] = sw.elapsedMilliseconds;
      await e.stop();
      await e.setOutput('null');
      await _settle(800);
      r.addAll(analyzeSine(readWav(wavOut)));
    } catch (err) {
      r['error'] = '$err';
    }
    out.add(r);
    log('gapless $ext -> $r');
  }
  return out;
}

/// Troca o ganho de um EQ em 100 Hz a cada 10 ms enquanto toca um seno de
/// 440 Hz e procura estalos/pausas na saída gravada (comparando com a base).
/// A saída 'pcm' do mpv roda bem mais rápido que o tempo real, por isso o
/// sinal tem 5 minutos: assim dezenas de trocas caem no meio do áudio.
Future<Map<String, Object?>> testEqLive(
    EngineAdapter e, String media, String outDir, void Function(String) log) async {
  final res = <String, Object?>{};
  for (final variant in ['baseline', 'live']) {
    final wavOut = '$outDir\\eq_${e.name}_$variant.wav';
    _delete(wavOut);
    final r = <String, Object?>{};
    Timer? t;
    try {
      await e.setOutput('pcm', pcmFile: wavOut);
      await e.setEqGain(0);
      var updates = 0;
      var g = 6.0;
      if (variant == 'live') {
        t = Timer.periodic(const Duration(milliseconds: 10), (_) {
          g = -g;
          updates++;
          unawaited(e.setEqGain(g).catchError((Object err) => log('eq erro $err')));
        });
      }
      final sw = Stopwatch()..start();
      await e.playAndWait(['$media\\gapless\\full300.flac'], timeout: const Duration(seconds: 400));
      t?.cancel();
      r['wallMs'] = sw.elapsedMilliseconds;
      r['eqUpdates'] = updates;
      await e.stop();
      await e.setOutput('null');
      await _settle(800);
      r.addAll(analyzeSine(readWav(wavOut), expectSeconds: 300, boundarySeconds: null));
    } catch (err) {
      t?.cancel();
      r['error'] = '$err';
    }
    res[variant] = r;
    log('eq $variant -> $r');
  }
  await e.clearEq();
  return res;
}

/// Mede quadros de espectro por segundo (padrão e pedindo 16 ms).
Future<Map<String, Object?>> testFft(EngineAdapter e, String media, void Function(String) log) async {
  final stream = e.fftStream;
  if (stream == null) return {'supported': false};
  final res = <String, Object?>{'supported': true};
  // 'null' = sem dispositivo; 'wasapi-muted' = placa real com volume 0 e sessão muda.
  for (final output in ['null', 'wasapi-muted']) {
    await e.setOutput(output);
    for (final ms in [33, 16]) {
      final label = '${output}_${ms}ms';
      await e.setFftInterval(Duration(milliseconds: ms));
      var frames = 0, bands = 0;
      var maxV = 0.0;
      final gaps = <int>[];
      final clock = Stopwatch();
      final sub = stream.listen((b) {
        if (clock.isRunning) gaps.add(clock.elapsedMilliseconds);
        clock
          ..reset()
          ..start();
        frames++;
        bands = b.length;
        for (final v in b) {
          if (v > maxV) maxV = v;
        }
      });
      await e.start(['$media\\formats\\fade.opus']);
      await Future<void>.delayed(const Duration(seconds: 5));
      await sub.cancel();
      await e.stop();
      await _settle();
      gaps.sort();
      res[label] = {
        'frames': frames,
        'fps': frames / 5,
        'bands': bands,
        'maxValue': maxV,
        'intervaloMedianoMs': gaps.isEmpty ? null : gaps[gaps.length ~/ 2],
        'intervaloMaxMs': gaps.isEmpty ? null : gaps.last,
      };
      log('fft $label -> ${res[label]}');
    }
  }
  await e.setOutput('null');
  return res;
}

/// 20 s tocando (com espectro assinado, se houver); a CPU é medida por fora.
Future<Map<String, Object?>> testCpu(EngineAdapter e, String media, void Function(String) log) async {
  await e.setOutput('null');
  final sub = e.fftStream?.listen((_) {});
  final rss0 = ProcessInfo.currentRss;
  final started = DateTime.now();
  await e.start(['$media\\formats\\fade.opus']);
  await Future<void>.delayed(const Duration(seconds: 20));
  final r = <String, Object?>{
    'playStarted': started.toIso8601String(),
    'seconds': 20,
    'fftSubscribed': sub != null,
    'rssStartMB': rss0 / 1048576,
    'rssEndMB': ProcessInfo.currentRss / 1048576,
    'maxRssMB': ProcessInfo.maxRss / 1048576,
  };
  await sub?.cancel();
  await e.stop();
  log('cpu -> $r');
  return r;
}

/// Publica a sessão de mídia e toca 12 s; o SMTC é consultado por fora.
Future<Map<String, Object?>> testSmtc(EngineAdapter e, String media, void Function(String) log) async {
  await e.setOutput('null');
  final ok = await e.setMediaSession('Fade (teste SoundMix)', 'Alan Walker');
  await e.start(['$media\\formats\\fade.opus']);
  await Future<void>.delayed(const Duration(seconds: 12));
  await e.stop();
  final r = <String, Object?>{'mediaSessionSet': ok};
  log('smtc -> $r');
  return r;
}

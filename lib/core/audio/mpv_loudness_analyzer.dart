// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';

import 'loudness.dart';

/// Mede a loudness com um segundo mpv, mudo: toca o arquivo numa saída nula
/// sem relógio (o mais rápido que a CPU deixa) através do filtro `ebur128` do
/// FFmpeg, com pico real, e lê o resultado no fim do arquivo.
///
/// Não usa a medição nativa do `mpv_audio_kit` (`stream.loudnessScan`): ela é
/// uma só por processo, e quando o player principal carrega um arquivo no meio
/// de uma medição, o resultado sai com a loudness do arquivo dele (validado em
/// 08/12/2026). O filtro fica na cadeia deste player e não se mistura.
class MpvLoudnessAnalyzer implements LoudnessAnalyzer {
  MpvLoudnessAnalyzer({this.timeout = const Duration(minutes: 3)});

  /// Desiste de um arquivo depois disto.
  final Duration timeout;

  /// O rótulo que o `mpv_audio_kit` dá ao primeiro estágio `ebur128` da cadeia.
  static const _label = 'aek_ebur128_0';

  Player? _player;
  Future<void> _tail = Future.value();

  /// Uma medição de cada vez.
  Future<T> _serial<T>(Future<T> Function() op) {
    final result = _tail.then((_) => op());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<Player> _ready() async {
    var p = _player;
    if (p != null) return p;
    // Sem log próprio: o fim do arquivo e as falhas de abertura chegam por
    // eventos. (Os erros do FFmpeg, como os do decodificador, não param com
    // isto: o log do FFmpeg é global, e o mpv o entrega ao primeiro player
    // criado, o principal. Ver MpvAudioEngine._printError.)
    p = Player(configuration: const PlayerConfiguration(resumePlayback: false, logLevel: LogLevel.off));
    await p.initialized;
    await p.setAudioDriver('null');
    await p.setAudioNullUntimed(true);
    await p.setAudioEffects(const [
      Ebur128Effect(metadata: true, peak: {Ebur128Mode.true_}),
    ]);
    return _player = p;
  }

  @override
  Future<LoudnessMeasure?> measure(String path) => _serial(() async {
        final p = await _ready();
        // null = tocou até o fim; senão, o motivo de não ter tocado.
        final ended = Completer<String?>();
        // O fluxo repete o "terminou" do arquivo anterior: só vale depois de
        // um "não terminou" (este arquivo começou).
        var started = false;
        final subs = [
          p.stream.completed.listen((done) {
            if (!done) {
              started = true;
            } else if (started && !ended.isCompleted) {
              ended.complete(null);
            }
          }),
          p.stream.error.listen((e) {
            if (e is EndFileError && !ended.isCompleted) {
              ended.complete('não tocou (${e.reason.name}, ${e.code}: ${e.message})');
            }
          }),
        ];
        final sw = Stopwatch()..start();
        try {
          await p.open(Media(Uri.file(path).toString()), play: true);
          final failure = await ended.future.timeout(timeout, onTimeout: () => 'tempo esgotado');
          // Na falha, o arquivo que começou ainda está carregado: dá para ler
          // o que o mpv sabe dele.
          if (failure != null) return await _failed(path, failure, sw, started ? p : null);
          final raw = await p.getRawProperty('af-metadata/$_label');
          return parseEbur128(raw) ??
              await _failed(path, raw == null ? 'sem resultado' : 'resultado inválido (${_describe(raw)})', sw, p);
        } catch (e) {
          return await _failed(path, 'erro (${e.runtimeType})', sw, started ? p : null);
        } finally {
          for (final s in subs) {
            await s.cancel();
          }
          await p.stop();
        }
      });

  /// Registra por que [path] ficou sem medição. Só o formato e números, nunca
  /// o nome do arquivo (dados pessoais).
  Future<LoudnessMeasure?> _failed(String path, String why, Stopwatch sw, Player? loaded) async {
    final ms = sw.elapsedMilliseconds;
    final name = path.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    final format = dot < 0 ? '?' : name.substring(dot).toLowerCase();
    final about = loaded == null ? '' : await _about(loaded);
    final info = about.isEmpty ? '' : ' [$about]';
    debugPrint('SoundMix: loudness sem medição ($format): $why, em $ms ms$info');
    return null;
  }

  /// Duração, sinal e trilhas (tipo e codec) do arquivo carregado; vazio se
  /// nada carregou. Nada de títulos ou nomes.
  static Future<String> _about(Player p) async {
    Future<String> prop(String name) async {
      try {
        return await p.getRawProperty(name) ?? '?';
      } catch (_) {
        return '?';
      }
    }

    final count = int.tryParse(await prop('track-list/count')) ?? 0;
    if (count == 0) return '';
    final tracks = [
      for (var i = 0; i < min(count, 4); i++)
        '${await prop('track-list/$i/type')}/${await prop('track-list/$i/codec')}'
            '${await prop('track-list/$i/albumart') == 'yes' ? ' (capa)' : ''}',
    ];
    return '${await prop('duration')} s, ${await prop('audio-params/samplerate')} Hz, '
        '${await prop('audio-params/channel-count')} canais, trilhas: ${tracks.join(', ')}';
  }

  /// O que veio num resultado que não serviu: a loudness integrada, se veio,
  /// e quantos campos.
  static String _describe(String raw) {
    try {
      final meta = jsonDecode(raw);
      return meta is Map ? 'I=${meta['lavfi.r128.I']}, ${meta.length} campos' : 'não é um objeto';
    } on FormatException {
      return 'não é JSON, ${raw.length} caracteres';
    }
  }

  @override
  Future<void> dispose() async {
    await _tail;
    await _player?.dispose();
    _player = null;
  }
}

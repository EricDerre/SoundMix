// SPDX-License-Identifier: GPL-3.0-or-later
// Nivelamento de volume entre músicas (pedido em 08/12/2026): um ganho fixo
// por faixa ou por álbum, calculado da loudness EBU R128 de cada arquivo.
// Não comprime nada (a dinâmica da música fica intacta) e protege o pico.
import 'dart:async';
import 'dart:math';
import 'dart:ui' show AppLifecycleState;

import 'package:flutter/foundation.dart';

import '../audio/audio_engine.dart';
import '../audio/loudness.dart';
import '../db/app_database.dart';
import 'queue_player.dart';

enum LevelingMode { off, track, album }

/// Se o app aparece na tela, para medir o resto da biblioteca. O inactive
/// conta: é o app visível sem o foco (cortina de notificações, diálogo do
/// sistema, tela dividida). Depois de instalar pelo adb, o HyperOS deixou o
/// app assim por minutos, e a medição parou.
bool isOnScreen(AppLifecycleState? state) => state == AppLifecycleState.resumed || state == AppLifecycleState.inactive;

class Leveler {
  Leveler({
    required this.engine,
    required this.db,
    required this.analyzer,
    required this.queue,
    required this.libraryAllowed,
  });

  final AudioEngine engine;
  final AppDatabase db;
  final LoudnessAnalyzer analyzer;
  final QueuePlayer queue;

  /// Se pode medir o resto da biblioteca agora. O app passa "está na tela":
  /// com a tela apagada, só mede a faixa atual e as próximas da fila.
  final bool Function() libraryAllowed;

  static const _modeKey = 'leveling';

  /// O jeito de medir. Quando muda, as medições antigas são refeitas.
  static const method = 'ebur128-1';
  static const _methodKey = 'loudness_method';

  /// A revisão do medidor. Quando sobe (o medidor passou a abrir arquivos que
  /// não abria), as faixas que não deu para medir são medidas de novo.
  static const revision = 2;
  static const _revisionKey = 'loudness_revision';

  /// Quantas faixas da fila, a partir da atual, são medidas antes das outras.
  static const lookAhead = 4;

  LevelingMode _mode = LevelingMode.track;
  int? _trackId;
  double? _applied;
  Future<void> _applyTail = Future.value();
  bool _measuring = false;
  bool _again = false;
  StreamSubscription<QueueState>? _sub;
  // Para o log: medições desta sessão, quantas falharam, tempo total e o pior.
  var _measuredCount = 0, _failedCount = 0, _measuredMs = 0, _slowestMs = 0, _reportedCount = 0;

  LevelingMode get mode => _mode;

  Future<void> init() async {
    if (await db.setting(_methodKey) != method) {
      // A primeira versão usava a medição nativa do mpv_audio_kit, que podia
      // sair com a loudness de outro arquivo: mede tudo de novo.
      await db.resetLoudness();
      await db.putSetting(_methodKey, method);
      await db.putSetting(_revisionKey, '$revision');
    } else if (await db.setting(_revisionKey) != '$revision') {
      await db.retryFailedLoudness();
      await db.putSetting(_revisionKey, '$revision');
    }
    final counts = {for (final r in await db.loudnessCounts().get()) r.loudnessState: r.n};
    debugPrint(
      'SoundMix: loudness ${counts[1] ?? 0} medidas, ${counts[2] ?? 0} sem medição, ${counts[0] ?? 0} a medir',
    );
    final saved = await db.setting(_modeKey);
    _mode = LevelingMode.values.firstWhere((m) => m.name == saved, orElse: () => LevelingMode.track);
    _sub = queue.states.listen(_onQueue);
    _onQueue(queue.state);
  }

  Future<void> setMode(LevelingMode mode) async {
    _mode = mode;
    await db.putSetting(_modeKey, mode.name);
    final t = queue.state.current;
    if (t != null) await _apply(t);
    unawaited(pump());
  }

  void _onQueue(QueueState q) {
    final t = q.current;
    if (t == null || t.id == _trackId) return;
    _trackId = t.id;
    unawaited(_apply(t));
    unawaited(pump());
  }

  /// O ganho de [t] agora, pelo modo escolhido.
  Future<double> gainFor(Track t) async {
    if (_mode == LevelingMode.off) return 0;
    if (_mode == LevelingMode.album && t.albumKey.isNotEmpty) {
      final rows = await db.albumLoudness(t.albumKey).get();
      final measured = [
        for (final r in rows)
          if (r.loudness != null) (loudness: r.loudness!, durationMs: r.durationMs ?? 0),
      ];
      if (measured.isNotEmpty) {
        final peak = rows.map((r) => r.truePeak ?? 0).reduce(max);
        return levelingGain(loudness: albumLoudness(measured), truePeak: peak);
      }
    }
    final own = await db.trackLoudness(t.id).getSingleOrNull();
    if (own != null && own.loudnessState == 1 && own.loudness != null) {
      return levelingGain(loudness: own.loudness!, truePeak: own.truePeak ?? 0);
    }
    return _typicalGain();
  }

  /// O ganho de uma faixa sem medição (nova, ou que não deu para medir): o da
  /// faixa típica da biblioteca, para ela não tocar bem mais alta que as
  /// medidas. Só abaixa, porque o pico dela é desconhecido. Sem nenhuma
  /// medição, 0 dB.
  Future<double> _typicalGain() async {
    final median = await db.medianLoudness().getSingleOrNull();
    return median == null ? 0 : (levelingTarget - median).clamp(-12.0, 0.0);
  }

  /// Aplica o ganho de [t], se ela ainda é a faixa atual. Só no começo da
  /// faixa: mudar no meio seria um salto de volume (a exceção é a faixa que
  /// começou sem medição). Um pedido de cada vez, na ordem em que chegaram,
  /// para um cálculo antigo não passar por cima de um novo.
  Future<void> _apply(Track t) {
    final done = _applyTail.then((_) async {
      if (queue.state.current?.id != t.id) return;
      final gain = await gainFor(t);
      if (gain == _applied) return;
      _applied = gain;
      await engine.setGain(gain);
    });
    _applyTail = done.then((_) {}, onError: (_) {});
    return done;
  }

  /// Mede o que falta: a faixa atual e as próximas da fila primeiro; o resto
  /// da biblioteca só quando [libraryAllowed]. Uma medição de cada vez; um
  /// pedido que chega no meio de uma medição é atendido quando ela acaba.
  Future<void> pump() async {
    if (_mode == LevelingMode.off) return;
    if (_measuring) {
      _again = true;
      return;
    }
    _measuring = true;
    try {
      while (_mode != LevelingMode.off) {
        _again = false;
        final q = queue.state;
        final soon = [for (var i = q.index; i < min(q.items.length, q.index + lookAhead); i++) q.items[i].id];
        final next = await db.tracksToMeasure(soon, 1).getSingleOrNull();
        if (next == null || (!soon.contains(next.id) && !libraryAllowed())) {
          // Pediram de novo enquanto media (o app voltou à tela, a fila andou):
          // confere outra vez antes de parar.
          if (_again) continue;
          if (next == null && _reportedCount != _measuredCount) _report(', nada mais a medir');
          break;
        }
        final sw = Stopwatch()..start();
        final m = await analyzer.measure(next.path);
        await db.saveLoudness(next.id, loudness: m?.integrated, truePeak: m?.truePeak);
        _measuredCount++;
        if (m == null) _failedCount++;
        _measuredMs += sw.elapsedMilliseconds;
        _slowestMs = max(_slowestMs, sw.elapsedMilliseconds);
        if (_measuredCount % 25 == 1) _report('');
        // A faixa atual começou sem medição: aplica agora, uma vez só.
        final current = queue.state.current;
        if (current != null && current.id == next.id) await _apply(current);
      }
    } finally {
      _measuring = false;
    }
  }

  /// Só números, nunca nomes de arquivos (dados pessoais).
  void _report(String end) {
    _reportedCount = _measuredCount;
    debugPrint(
      'SoundMix: loudness $_measuredCount faixas medidas ($_failedCount sem medição), '
      '${_measuredMs ~/ _measuredCount} ms por faixa, a mais lenta $_slowestMs ms$end',
    );
  }

  Future<void> dispose() async {
    await _sub?.cancel();
  }
}

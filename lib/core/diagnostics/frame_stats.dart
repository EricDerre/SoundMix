// SPDX-License-Identifier: GPL-3.0-or-later
// Medidor de quadros para testes de desempenho (o método do spike S8).
//
// Liga só na compilação: --dart-define=SOUNDMIX_FRAME_STATS=true, de
// preferência num build de perfil. A cada 5 s com quadros, escreve no log
// (logcat no Android) uma linha "SoundMix quadros: ...". No Android, role a
// lista com toques de verdade (adb shell input swipe): a rolagem automática não
// acelera o processador.
import 'dart:math';
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

class FrameStats {
  static const enabled = bool.fromEnvironment('SOUNDMIX_FRAME_STATS');

  static void install() {
    if (!enabled) return;
    final window = <FrameTiming>[];
    final clock = Stopwatch()..start();
    SchedulerBinding.instance.addTimingsCallback((timings) {
      window.addAll(timings);
      if (clock.elapsed < const Duration(seconds: 5)) return;
      final refresh = SchedulerBinding.instance.platformDispatcher.displays.first.refreshRate;
      debugPrint('SoundMix quadros: ${summarize(window, refresh)}');
      window.clear();
      clock.reset();
    });
  }

  /// Resumo de uma janela de quadros. Quadros perdidos vêm do intervalo entre
  /// o início de quadros seguidos (acima de 200 ms é pausa, não perda).
  static String summarize(List<FrameTiming> frames, double refreshRate) {
    if (frames.isEmpty) return 'nenhum quadro';
    final budget = 1000 / refreshRate;
    List<double> ms(Duration Function(FrameTiming) f) => [for (final t in frames) f(t).inMicroseconds / 1000]..sort();
    String p(List<double> v, double q) => v[min(v.length - 1, (q * v.length).floor())].toStringAsFixed(1);
    final build = ms((t) => t.buildDuration);
    final raster = ms((t) => t.rasterDuration);
    final starts = [for (final t in frames) t.timestampInMicroseconds(FramePhase.vsyncStart)]..sort();
    var moving = 0, dropped = 0;
    for (var i = 1; i < starts.length; i++) {
      final gap = (starts[i] - starts[i - 1]) / 1000;
      if (gap > 200) continue;
      moving++;
      dropped += max(0, (gap / budget).round() - 1);
    }
    final pct = moving == 0 ? 0 : 100 * dropped / (moving + dropped);
    return '${frames.length} quadros a ${refreshRate.round()} Hz, perdidos $dropped (${pct.toStringAsFixed(1)}%), '
        'montar p50/p90/p99 ${p(build, .5)}/${p(build, .9)}/${p(build, .99)} ms, '
        'desenhar p50/p90/p99 ${p(raster, .5)}/${p(raster, .9)}/${p(raster, .99)} ms';
  }
}

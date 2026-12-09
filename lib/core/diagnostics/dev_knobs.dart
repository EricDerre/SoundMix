// SPDX-License-Identifier: GPL-3.0-or-later
// Chaves de desenvolvimento, para medir variações sem reinstalar o app.
//
// Só existem quando o app é compilado com --dart-define=SOUNDMIX_DEV_KNOBS=true.
// No Android, cada chave é uma propriedade do sistema que o adb muda:
//   adb shell setprop debug.soundmix.audio_buffer_ms 2000
// e vale na próxima vez que o app abrir (am force-stop e abrir de novo).
import 'dart:io';

class DevKnobs {
  static const enabled = bool.fromEnvironment('SOUNDMIX_DEV_KNOBS');

  /// O tamanho do buffer de áudio pedido pela chave, ou null.
  static Duration? audioBuffer() {
    final ms = int.tryParse(_prop('debug.soundmix.audio_buffer_ms') ?? '');
    return ms == null || ms <= 0 || ms > 10000 ? null : Duration(milliseconds: ms);
  }

  /// O formato de saída pedido ao mpv (`s16`, `float`...), ou null.
  /// adb shell setprop debug.soundmix.audio_format s16
  static String? audioFormat() => _prop('debug.soundmix.audio_format');

  static String? _prop(String name) {
    if (!enabled || !Platform.isAndroid) return null;
    try {
      final r = Process.runSync('getprop', [name]);
      final v = (r.stdout as String).trim();
      return v.isEmpty ? null : v;
    } catch (_) {
      return null;
    }
  }
}

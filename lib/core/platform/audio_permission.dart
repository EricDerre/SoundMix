// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:flutter/services.dart';

/// Permissão de ler as músicas do aparelho (Android). No Windows não existe.
/// O pedido aparece só quando a pessoa manda procurar músicas.
class AudioPermission {
  static const _channel = MethodChannel('soundmix/permissions');

  /// Pede a permissão se ainda não foi dada. Devolve se o app pode ler as músicas.
  static Future<bool> request() async {
    if (!Platform.isAndroid) return true;
    return await _channel.invokeMethod<bool>('requestAudio') ?? false;
  }

  /// Só confere, sem pedir nada.
  static Future<bool> granted() async {
    if (!Platform.isAndroid) return true;
    return await _channel.invokeMethod<bool>('hasAudio') ?? false;
  }
}

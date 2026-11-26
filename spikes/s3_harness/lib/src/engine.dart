// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:async';

/// O que cada motor de áudio precisa oferecer para rodar os testes do S3.
/// Os adaptadores estendem esta classe (os métodos opcionais têm padrão).
abstract class EngineAdapter {
  String get name;

  /// Mensagens de erro do motor coletadas durante os testes.
  List<String> get errors;

  Future<void> init();

  /// Saída de áudio: 'null' (toca sem som, em tempo real), 'pcm' (grava a
  /// saída em [pcmFile]) ou um driver real ('wasapi', 'auto').
  Future<void> setOutput(String driver, {String? pcmFile});

  Future<void> setGapless(bool on);

  /// Começa a tocar a lista e retorna assim que o comando foi aceito.
  Future<void> start(List<String> paths);

  /// Toca a lista e espera a última faixa terminar.
  Future<void> playAndWait(List<String> paths, {required Duration timeout});

  Stream<Duration> get positionStream;

  Duration get currentDuration;

  Future<void> stop();

  /// Ganho (dB) de um filtro de EQ em 100 Hz, trocado com a música tocando.
  Future<void> setEqGain(double db);

  Future<void> clearEq();

  /// Espectro (bandas de 0 a 1), se o motor oferecer.
  Stream<List<double>>? get fftStream => null;

  /// Ajusta o intervalo de emissão do espectro, se suportado.
  Future<bool> setFftInterval(Duration interval) async => false;

  /// Repete a faixa atual indefinidamente, se suportado.
  Future<void> setLoopFile(bool on) async {}

  /// Publica título/artista nos controles de mídia do sistema, se suportado.
  Future<bool> setMediaSession(String title, String artist) async => false;

  Future<void> dispose();
}

// SPDX-License-Identifier: GPL-3.0-or-later
// Porte de src/core/fingerprinting/algorithm.rs do SongRec (GPL-3.0).
// Constantes e índices idênticos ao original; a única diferença é usar
// double (64 bits) em vez de f32.
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fftea/fftea.dart';

import 'signature.dart';

/// Janela de Hanning de 2050 pontos sem o primeiro e o último zero
/// (mesmos valores da tabela HANNING_WINDOW_2048_MULTIPLIERS).
final Float64List _hanning = Float64List.fromList(
    List.generate(2048, (i) => 0.5 * (1 - math.cos(2 * math.pi * (i + 1) / 2049))));

class SignatureGenerator {
  SignatureGenerator._(int numberSamples)
      : _sig = DecodedSignature(sampleRateHz: 16000, numberSamples: numberSamples);

  final DecodedSignature _sig;
  final Int16List _ring = Int16List(2048);
  int _ringIndex = 0;
  final Float64List _reordered = Float64List(2048);
  final List<Float64List> _fftOutputs = List.generate(256, (_) => Float64List(1025));
  int _fftIndex = 0; // u8
  final List<Float64List> _spread = List.generate(256, (_) => Float64List(1025));
  int _spreadIndex = 0; // u8
  final Float64List _spreadCopy = Float64List(1025);
  int _numSpreadFftsDone = 0;
  final FFT _fft = FFT(2048);

  /// Gera a assinatura de áudio mono, 16 kHz, 16 bits (o ideal são ~12 s).
  static DecodedSignature fromSamples(Int16List samples) {
    final g = SignatureGenerator._(samples.length);
    final chunks = samples.length ~/ 128;
    for (var c = 0; c < chunks; c++) {
      g._doFft(samples, c * 128);
      g._doPeakSpreading();
      g._numSpreadFftsDone++;
      if (g._numSpreadFftsDone >= 46) g._doPeakRecognition();
    }
    return g._sig;
  }

  void _doFft(Int16List src, int offset) {
    _ring.setRange(_ringIndex, _ringIndex + 128, src, offset);
    _ringIndex = (_ringIndex + 128) & 2047;
    for (var i = 0; i < 2048; i++) {
      _reordered[i] = _ring[(i + _ringIndex) & 2047] * _hanning[i];
    }
    final spec = _fft.realFft(_reordered);
    final out = _fftOutputs[_fftIndex];
    for (var i = 0; i <= 1024; i++) {
      final c = spec[i];
      final v = (c.x * c.x + c.y * c.y) / 131072.0; // / (1 << 17)
      out[i] = v > 0.0000000001 ? v : 0.0000000001;
    }
    _fftIndex = (_fftIndex + 1) & 255;
  }

  void _doPeakSpreading() {
    final real = _fftOutputs[(_fftIndex - 1) & 255];
    final spread = _spread[_spreadIndex];
    spread.setAll(0, real);
    // Espalhamento no domínio da frequência
    for (var p = 0; p <= 1022; p++) {
      var m = spread[p];
      if (spread[p + 1] > m) m = spread[p + 1];
      if (spread[p + 2] > m) m = spread[p + 2];
      spread[p] = m;
    }
    // Espalhamento no domínio do tempo
    _spreadCopy.setAll(0, spread);
    for (final former in const [1, 3, 6]) {
      final f = _spread[(_spreadIndex - former) & 255];
      for (var p = 0; p <= 1024; p++) {
        if (_spreadCopy[p] > f[p]) f[p] = _spreadCopy[p];
      }
    }
    _spreadIndex = (_spreadIndex + 1) & 255;
  }

  static double _magnitude(double x) {
    final l = math.log(x);
    return (l > 1.0 / 64.0 ? l : 1.0 / 64.0) * 1477.3 + 6144.0;
  }

  // Conversões no estilo do Rust: float→inteiro satura e NaN vira 0.
  static int _f2i32(double x) {
    if (x.isNaN) return 0;
    if (x >= 2147483647) return 2147483647;
    if (x <= -2147483648) return -2147483648;
    return x.truncate();
  }

  static int _f2u16(double x) {
    if (x.isNaN || x <= 0) return 0;
    if (x >= 65535) return 65535;
    return x.truncate();
  }

  static int _band(int hz) {
    if (hz >= 250 && hz <= 519) return 0;
    if (hz >= 520 && hz <= 1449) return 1;
    if (hz >= 1450 && hz <= 3499) return 2;
    if (hz >= 3500 && hz <= 5500) return 3;
    return -1;
  }

  void _doPeakRecognition() {
    final f46 = _fftOutputs[(_fftIndex - 46) & 255];
    final s49 = _spread[(_spreadIndex - 49) & 255];
    for (var bin = 10; bin <= 1014; bin++) {
      final v = f46[bin];
      // Grande o bastante para ser um pico
      if (v < 1.0 / 64.0 || v < s49[bin - 1]) continue;
      // Máximo local na frequência
      var maxN = 0.0;
      for (final off in const [-10, -7, -4, -3, 1, 2, 5, 8]) {
        final x = s49[bin + off];
        if (x > maxN) maxN = x;
      }
      if (!(v > maxN)) continue;
      // Máximo local no tempo
      var maxO = maxN;
      for (final off in const [-53, -45, 165, 172, 179, 186, 193, 200, 214, 221, 228, 235, 242, 249]) {
        final x = _spread[(_spreadIndex + off) & 255][bin - 1];
        if (x > maxO) maxO = x;
      }
      if (!(v > maxO)) continue;

      final pass = _numSpreadFftsDone - 46;
      final m = _magnitude(v);
      final mb = _magnitude(f46[bin - 1]);
      final ma = _magnitude(f46[bin + 1]);
      final var1 = m * 2.0 - mb - ma;
      final var2 = (ma - mb) * 32.0 / var1;
      final corrected = (bin * 64 + _f2i32(var2)) & 0xFFFF; // as u16 (corta bits)
      final band = _band(_f2i32(corrected * (16000.0 / 2.0 / 1024.0 / 64.0)));
      if (band < 0) continue;
      _sig.peaksByBand[band].add(FrequencyPeak(pass, _f2u16(m), corrected));
    }
  }
}

// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Canal esquerdo de um WAV, normalizado para -1..1.
class WavData {
  WavData(this.sampleRate, this.channels, this.left);
  final int sampleRate;
  final int channels;
  final Float64List left;
}

/// Lê WAV PCM (16/24/32 bits) ou float (32/64 bits), inclusive com o
/// tamanho do bloco "data" não finalizado (arquivo gravado ao vivo).
WavData readWav(String path) {
  final bytes = File(path).readAsBytesSync();
  final bd = ByteData.sublistView(bytes);
  String tag(int o) => String.fromCharCodes(bytes.sublist(o, o + 4));
  if (bytes.length < 12 || tag(0) != 'RIFF' || tag(8) != 'WAVE') {
    throw FormatException('não é WAV: $path');
  }
  var o = 12;
  int? fmt, ch, sr, bits;
  var dataOffset = -1;
  var dataLen = 0;
  while (o + 8 <= bytes.length) {
    final id = tag(o);
    var len = bd.getUint32(o + 4, Endian.little);
    final body = o + 8;
    if (id == 'fmt ') {
      fmt = bd.getUint16(body, Endian.little);
      ch = bd.getUint16(body + 2, Endian.little);
      sr = bd.getUint32(body + 4, Endian.little);
      bits = bd.getUint16(body + 14, Endian.little);
      if (fmt == 0xFFFE && len >= 26) {
        fmt = bd.getUint16(body + 24, Endian.little); // subformato (GUID)
      }
    } else if (id == 'data') {
      dataOffset = body;
      if (len == 0 || len == 0xFFFFFFFF || body + len > bytes.length) {
        len = bytes.length - body;
      }
      dataLen = len;
      break;
    }
    o = body + len + (len.isOdd ? 1 : 0);
  }
  if (fmt == null || ch == null || sr == null || bits == null || dataOffset < 0) {
    throw FormatException('WAV sem "fmt " ou "data": $path');
  }
  final bytesPerSample = bits ~/ 8;
  final frameSize = bytesPerSample * ch;
  final frames = dataLen ~/ frameSize;
  final left = Float64List(frames);
  for (var i = 0; i < frames; i++) {
    final p = dataOffset + i * frameSize;
    double v;
    if (fmt == 3 && bits == 32) {
      v = bd.getFloat32(p, Endian.little);
    } else if (fmt == 3 && bits == 64) {
      v = bd.getFloat64(p, Endian.little);
    } else if (fmt == 1 && bits == 16) {
      v = bd.getInt16(p, Endian.little) / 32768.0;
    } else if (fmt == 1 && bits == 32) {
      v = bd.getInt32(p, Endian.little) / 2147483648.0;
    } else if (fmt == 1 && bits == 24) {
      var x = bytes[p] | (bytes[p + 1] << 8) | (bytes[p + 2] << 16);
      if (x & 0x800000 != 0) x -= 0x1000000;
      v = x / 8388608.0;
    } else {
      throw FormatException('formato WAV não suportado: fmt=$fmt bits=$bits');
    }
    left[i] = v;
  }
  return WavData(sr, ch, left);
}

/// Verifica a continuidade de um seno puro de [freq] Hz.
///
/// Usa a recorrência do seno: x[n] = 2·cos(ω)·x[n-1] − x[n-2]. Num seno
/// contínuo o resíduo fica perto de zero; uma pausa, corte ou salto de fase
/// gera um pico. Também mede quantas amostras sobram/faltam em relação ao
/// esperado e a maior sequência de amostras quase nulas (pausa).
Map<String, Object> analyzeSine(
  WavData w, {
  double freq = 440,
  double expectSeconds = 6.0,
  double? boundarySeconds = 3.021292,
}) {
  final x = w.left;
  var start = 0;
  while (start < x.length && x[start].abs() < 1e-3) {
    start++;
  }
  var end = x.length - 1;
  while (end > start && x[end].abs() < 1e-3) {
    end--;
  }
  if (end - start < 1000) {
    return {'error': 'sinal vazio ou curto demais', 'samples': x.length};
  }
  final c = 2 * math.cos(2 * math.pi * freq / w.sampleRate);
  double res(int n) => (x[n] - c * x[n - 1] + x[n - 2]).abs();

  final b = boundarySeconds == null
      ? -1
      : start + (boundarySeconds * w.sampleRate).round();
  const win = 2400; // ±50 ms a 48 kHz
  var maxRes = 0.0, maxAt = start;
  var maxNear = 0.0, maxElsewhere = 0.0;
  var spikes = 0;
  final residuals = <double>[];
  for (var n = start + 2; n <= end; n++) {
    final r = res(n);
    if (n % 97 == 0) residuals.add(r);
    if (r > maxRes) {
      maxRes = r;
      maxAt = n;
    }
    if (r > 0.005) spikes++;
    if (b >= 0 && (n - b).abs() <= win) {
      if (r > maxNear) maxNear = r;
    } else if (r > maxElsewhere) {
      maxElsewhere = r;
    }
  }
  residuals.sort();
  final median = residuals.isEmpty ? 0.0 : residuals[residuals.length ~/ 2];

  var longestRun = 0, run = 0;
  for (var n = start; n <= end; n++) {
    if (x[n].abs() < 2e-3) {
      run++;
      if (run > longestRun) longestRun = run;
    } else {
      run = 0;
    }
  }
  final active = end - start + 1;
  final expected = (expectSeconds * w.sampleRate).round();
  double r6(double v) => double.parse(v.toStringAsFixed(6));
  return {
    'sampleRate': w.sampleRate,
    'activeSamples': active,
    'deltaSamples': active - expected,
    'deltaMs': r6((active - expected) * 1000 / w.sampleRate),
    'longestSilenceMs': r6(longestRun * 1000 / w.sampleRate),
    'maxResidual': r6(maxRes),
    'maxResidualAtSec': r6((maxAt - start) / w.sampleRate),
    'maxResidualNearBoundary': r6(maxNear),
    'maxResidualElsewhere': r6(maxElsewhere),
    'medianResidual': r6(median),
    'spikesAbove0_005': spikes,
  };
}

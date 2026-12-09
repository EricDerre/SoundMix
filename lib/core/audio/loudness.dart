// SPDX-License-Identifier: GPL-3.0-or-later
// Loudness (EBU R128) e o ganho do nivelamento de volume, estilo ReplayGain:
// um ganho fixo por faixa ou por álbum, que não mexe na dinâmica da música.
import 'dart:convert';
import 'dart:math';

/// A medição de um arquivo.
class LoudnessMeasure {
  const LoudnessMeasure({required this.integrated, required this.truePeak});

  /// Altura média integrada, em LUFS.
  final double integrated;

  /// Pico real, em dBTP.
  final double truePeak;
}

/// Mede a loudness de arquivos sem tocá-los no alto-falante (um motor à parte, mudo).
abstract interface class LoudnessAnalyzer {
  /// Mede [path]. Devolve null quando não dá (arquivo estragado, sem áudio...).
  Future<LoudnessMeasure?> measure(String path);

  Future<void> dispose();
}

/// Altura de referência: a do ReplayGain 2.0.
const levelingTarget = -18.0;

/// O pico depois do ganho não passa disto (folga para não distorcer).
const peakCeiling = -1.0;

/// O ganho para levar [loudness] ao [target], sem o pico passar do teto e
/// dentro de ±12 dB (o limite do mpv).
double levelingGain({required double loudness, required double truePeak, double target = levelingTarget}) {
  var gain = target - loudness;
  final headroom = peakCeiling - truePeak;
  if (gain > headroom) gain = headroom;
  return gain.clamp(-12.0, 12.0);
}

/// Um pico linear (1,0 = fundo de escala) em dB. Sem pico conhecido (null ou
/// 0), assume o pior caso, 0 dB, para nunca subir o volume às cegas.
double peakDb(double? linear) => linear == null || linear <= 0 ? 0 : 20 * log(linear) / ln10;

/// Lê o resultado do filtro `ebur128` do FFmpeg (os metadados `lavfi.r128.*`
/// do último quadro, que o mpv entrega como JSON): a loudness integrada do
/// arquivo inteiro e o maior pico real dos canais, que vem linear. Devolve
/// null sem medição válida (nada acima do limiar de silêncio dá -70 LUFS).
LoudnessMeasure? parseEbur128(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  Map<String, Object?> meta;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;
    meta = decoded.cast<String, Object?>();
  } on FormatException {
    return null;
  }
  double? field(String key) {
    final v = meta['lavfi.r128.$key'];
    return v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);
  }

  final integrated = field('I');
  if (integrated == null || !integrated.isFinite || integrated <= -70) return null;
  final peaks = [
    field('true_peak'),
    for (var ch = 0; ch < 8; ch++) field('true_peaks_ch$ch'),
  ].whereType<double>();
  return LoudnessMeasure(integrated: integrated, truePeak: peakDb(peaks.isEmpty ? null : peaks.reduce(max)));
}

/// A loudness de um álbum a partir das faixas: média da energia, pesada pela
/// duração (aproxima a medição do álbum inteiro de uma vez).
double albumLoudness(List<({double loudness, int durationMs})> tracks) {
  var energy = 0.0, total = 0.0;
  for (final t in tracks) {
    final w = max(t.durationMs, 1).toDouble();
    energy += w * pow(10, t.loudness / 10);
    total += w;
  }
  return 10 * log(energy / total) / ln10;
}

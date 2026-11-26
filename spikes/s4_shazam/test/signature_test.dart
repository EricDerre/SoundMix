// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:s4_shazam/s4_shazam.dart';
import 'package:test/test.dart';

// Mesmos cenários dos testes do signature_format.rs do SongRec.
DecodedSignature sample() {
  final s = DecodedSignature(sampleRateHz: 16000, numberSamples: 16000 * 3);
  s.peaksByBand[0].addAll([FrequencyPeak(1, 100, 30), FrequencyPeak(300, 200, 40)]);
  s.peaksByBand[1].add(FrequencyPeak(2, 110, 60));
  s.peaksByBand[3].addAll([FrequencyPeak(5, 120, 900), FrequencyPeak(6, 130, 901)]);
  return s;
}

Uint8List withValidCrc(Uint8List d) {
  final c = Uint8List.fromList(d);
  if (c.length >= 8) {
    ByteData.sublistView(c).setUint32(4, crc32(Uint8List.sublistView(c, 8)), Endian.little);
  }
  return c;
}

void main() {
  test('CRC-32 bate com o valor de referência do zlib', () {
    expect(crc32(Uint8List.fromList(utf8.encode('123456789'))), 0xCBF43926);
  });

  test('a assinatura sobrevive a ida e volta em binário', () {
    final d = DecodedSignature.decodeFromBinary(sample().encodeToBinary());
    expect(d.sampleRateHz, 16000);
    expect(d.numberSamples, 16000 * 3);
    expect(d.peaksByBand[0].length, 2);
    expect(d.peaksByBand[0][1].fftPassNumber, 300); // usou o marcador 0xff
    expect(d.peaksByBand[3][1].correctedPeakFrequencyBin, 901);
  });

  test('cabeçalho igual ao do SongRec', () {
    final b = ByteData.sublistView(sample().encodeToBinary());
    expect(b.getUint32(0, Endian.little), 0xcafe2580);
    expect(b.getUint32(12, Endian.little), 0x94119c00);
    expect(b.getUint32(28, Endian.little), 3 << 27);
    expect(b.getUint32(40, Endian.little), 16000 * 3 + 3840);
    expect(b.getUint32(44, Endian.little), 0x7c0000);
    expect(b.getUint32(48, Endian.little), 0x40000000);
  });

  test('assinaturas truncadas são erro', () {
    final data = sample().encodeToBinary();
    for (var n = 0; n < data.length; n++) {
      expect(() => DecodedSignature.decodeFromBinary(Uint8List.sublistView(data, 0, n)),
          throwsFormatException);
      expect(() => DecodedSignature.decodeFromBinary(withValidCrc(Uint8List.sublistView(data, 0, n))),
          throwsFormatException);
    }
  });

  test('URI tem o prefixo certo e volta igual', () {
    final uri = sample().encodeToUri();
    expect(uri, startsWith(dataUriPrefix));
    expect(DecodedSignature.decodeFromUri(uri).totalPeaks, 5);
  });

  test('o gerador acha picos num acorde e respeita as faixas', () {
    // 12 s de um acorde (440 + 880 + 2000 Hz) a 16 kHz, com leve modulação
    final n = 12 * 16000;
    final pcm = Int16List(n);
    for (var i = 0; i < n; i++) {
      final t = i / 16000;
      final env = 0.6 + 0.4 * math.sin(2 * math.pi * 0.7 * t);
      final v = env *
          (math.sin(2 * math.pi * 440 * t) + 0.6 * math.sin(2 * math.pi * 880 * t) +
              0.4 * math.sin(2 * math.pi * 2000 * t));
      pcm[i] = (v * 6000).round();
    }
    final sig = SignatureGenerator.fromSamples(pcm);
    expect(sig.totalPeaks, greaterThan(0));
    for (var band = 0; band < 4; band++) {
      for (final p in sig.peaksByBand[band]) {
        final hz = p.frequencyHz;
        expect(hz, inInclusiveRange(250, 5501));
      }
    }
    // ida e volta da assinatura gerada
    final back = DecodedSignature.decodeFromBinary(sig.encodeToBinary());
    expect(back.totalPeaks, sig.totalPeaks);
  });
}

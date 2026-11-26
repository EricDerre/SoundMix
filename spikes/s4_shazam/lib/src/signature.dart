// SPDX-License-Identifier: GPL-3.0-or-later
// Porte de src/core/fingerprinting/signature_format.rs do SongRec (GPL-3.0).
import 'dart:convert';
import 'dart:typed_data';

const dataUriPrefix = 'data:audio/vnd.shazam.sig;base64,';

class FrequencyPeak {
  FrequencyPeak(this.fftPassNumber, this.peakMagnitude, this.correctedPeakFrequencyBin);

  final int fftPassNumber; // u32
  final int peakMagnitude; // u16
  final int correctedPeakFrequencyBin; // u16

  /// Frequência em Hz (16 kHz, 1024 bins úteis, bin multiplicado por 64).
  double get frequencyHz => correctedPeakFrequencyBin * (16000.0 / 2.0 / 1024.0 / 64.0);
}

/// Faixas de frequência: 0 = 250–520 Hz, 1 = 520–1450, 2 = 1450–3500, 3 = 3500–5500.
class DecodedSignature {
  DecodedSignature({required this.sampleRateHz, required this.numberSamples});

  final int sampleRateHz;
  final int numberSamples;
  final List<List<FrequencyPeak>> peaksByBand = List.generate(4, (_) => <FrequencyPeak>[]);

  int get totalPeaks => peaksByBand.fold(0, (s, l) => s + l.length);

  static int _sampleRateId(int hz) => switch (hz) {
        8000 => 1,
        11025 => 2,
        16000 => 3,
        32000 => 4,
        44100 => 5,
        48000 => 6,
        _ => throw ArgumentError('taxa de amostragem inválida: $hz'),
      };

  // (sample_rate as f32 * 0.24) as u32 — exato em inteiros para as taxas aceitas.
  static int _samplesBias(int hz) => (hz * 24) ~/ 100;

  Uint8List encodeToBinary() {
    final b = BytesBuilder();
    void u32(int v) => b.add((ByteData(4)..setUint32(0, v & 0xFFFFFFFF, Endian.little)).buffer.asUint8List());

    u32(0xcafe2580); // magic1
    u32(0); // crc32 (depois)
    u32(0); // size_minus_header (depois)
    u32(0x94119c00); // magic2
    u32(0);
    u32(0);
    u32(0); // void1
    u32(_sampleRateId(sampleRateHz) << 27);
    u32(0);
    u32(0); // void2
    u32(numberSamples + _samplesBias(sampleRateHz));
    u32((15 << 19) + 0x40000); // valor fixo
    u32(0x40000000);
    u32(0); // size_minus_header (depois)

    for (var band = 0; band < 4; band++) {
      final peaks = peaksByBand[band];
      if (peaks.isEmpty) continue;
      final pb = BytesBuilder();
      var pass = 0;
      for (final p in peaks) {
        if (p.fftPassNumber < pass) {
          throw StateError('picos fora de ordem na faixa $band');
        }
        if (p.fftPassNumber - pass >= 255) {
          pb.addByte(0xff);
          pb.add((ByteData(4)..setUint32(0, p.fftPassNumber, Endian.little)).buffer.asUint8List());
          pass = p.fftPassNumber;
        }
        pb.addByte(p.fftPassNumber - pass);
        pb.add((ByteData(2)..setUint16(0, p.peakMagnitude & 0xFFFF, Endian.little)).buffer.asUint8List());
        pb.add((ByteData(2)..setUint16(0, p.correctedPeakFrequencyBin & 0xFFFF, Endian.little))
            .buffer
            .asUint8List());
        pass = p.fftPassNumber;
      }
      final bytes = pb.toBytes();
      u32(0x60030040 + band);
      u32(bytes.length);
      b.add(bytes);
      for (var i = 0; i < (4 - bytes.length % 4) % 4; i++) {
        b.addByte(0);
      }
    }
    final out = b.toBytes();
    final bd = ByteData.sublistView(out);
    bd.setUint32(8, out.length - 48, Endian.little);
    bd.setUint32(48 + 4, out.length - 48, Endian.little);
    bd.setUint32(4, crc32(Uint8List.sublistView(out, 8)), Endian.little);
    return out;
  }

  String encodeToUri() => '$dataUriPrefix${base64.encode(encodeToBinary())}';

  static DecodedSignature decodeFromBinary(Uint8List data) {
    if (data.length <= 48 + 8) throw const FormatException('assinatura curta demais');
    final bd = ByteData.sublistView(data);
    int u32(int o) => bd.getUint32(o, Endian.little);
    if (u32(0) != 0xcafe2580 || u32(12) != 0x94119c00) {
      throw const FormatException('número mágico errado');
    }
    if (u32(8) != data.length - 48) throw const FormatException('tamanho errado');
    if (u32(4) != crc32(Uint8List.sublistView(data, 8))) {
      throw const FormatException('CRC errado');
    }
    final hz = switch (u32(28) >> 27) {
      1 => 8000,
      2 => 11025,
      3 => 16000,
      4 => 32000,
      5 => 44100,
      6 => 48000,
      _ => throw const FormatException('taxa de amostragem inválida'),
    };
    final n = u32(40) - _samplesBias(hz);
    if (n < 0) throw const FormatException('número de amostras errado');
    if (u32(48) != 0x40000000 || u32(52) != data.length - 48) {
      throw const FormatException('primeiro bloco errado');
    }
    final sig = DecodedSignature(sampleRateHz: hz, numberSamples: n);
    var o = 56;
    while (o < data.length) {
      if (o + 8 > data.length) throw const FormatException('bloco truncado');
      final band = (u32(o) - 0x60030040) & 0xFFFFFFFF;
      final size = u32(o + 4);
      if (band > 3) throw const FormatException('faixa de frequência inválida');
      final start = o + 8;
      final end = start + size;
      if (end > data.length) throw const FormatException('picos além do fim');
      var p = start;
      var pass = 0;
      while (p < end) {
        final off = data[p++];
        if (off == 0xff) {
          if (p + 4 > end) throw const FormatException('passo truncado');
          pass = u32(p);
          p += 4;
        } else {
          if (p + 4 > end) throw const FormatException('pico truncado');
          pass += off;
          sig.peaksByBand[band].add(FrequencyPeak(
            pass,
            bd.getUint16(p, Endian.little),
            bd.getUint16(p + 2, Endian.little),
          ));
          p += 4;
        }
      }
      o = end + (4 - size % 4) % 4;
    }
    return sig;
  }

  static DecodedSignature decodeFromUri(String uri) {
    if (!uri.startsWith(dataUriPrefix)) {
      throw FormatException('a assinatura deve começar com "$dataUriPrefix"');
    }
    return decodeFromBinary(base64.decode(uri.substring(dataUriPrefix.length)));
  }
}

final Uint32List _crcTable = () {
  final t = Uint32List(256);
  for (var n = 0; n < 256; n++) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      c = (c & 1) != 0 ? 0xEDB88320 ^ (c >>> 1) : c >>> 1;
    }
    t[n] = c;
  }
  return t;
}();

/// CRC-32 (IEEE 802.3), o mesmo do zlib e do crc32fast.
int crc32(Uint8List data) {
  var c = 0xFFFFFFFF;
  for (final byte in data) {
    c = _crcTable[(c ^ byte) & 0xFF] ^ (c >>> 8);
  }
  return (c ^ 0xFFFFFFFF) & 0xFFFFFFFF;
}

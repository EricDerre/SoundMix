// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';
import 'dart:typed_data';

/// Lê um WAV PCM 16 bits mono de 16 kHz (o formato que o gerador espera).
Int16List readWav16kMono(String path) {
  final bytes = File(path).readAsBytesSync();
  final bd = ByteData.sublistView(bytes);
  String tag(int o) => String.fromCharCodes(bytes.sublist(o, o + 4));
  if (tag(0) != 'RIFF' || tag(8) != 'WAVE') throw FormatException('não é WAV: $path');
  var o = 12;
  int? fmt, ch, sr, bits;
  while (o + 8 <= bytes.length) {
    final id = tag(o);
    final len = bd.getUint32(o + 4, Endian.little);
    final body = o + 8;
    if (id == 'fmt ') {
      fmt = bd.getUint16(body, Endian.little);
      ch = bd.getUint16(body + 2, Endian.little);
      sr = bd.getUint32(body + 4, Endian.little);
      bits = bd.getUint16(body + 14, Endian.little);
    } else if (id == 'data') {
      if (fmt != 1 || ch != 1 || sr != 16000 || bits != 16) {
        throw FormatException('esperado PCM 16 bits mono 16 kHz: fmt=$fmt ch=$ch sr=$sr bits=$bits');
      }
      final n = (body + len <= bytes.length ? len : bytes.length - body) ~/ 2;
      final out = Int16List(n);
      for (var i = 0; i < n; i++) {
        out[i] = bd.getInt16(body + i * 2, Endian.little);
      }
      return out;
    }
    o = body + len + (len.isOdd ? 1 : 0);
  }
  throw FormatException('WAV sem bloco data: $path');
}

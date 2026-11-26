// SPDX-License-Identifier: GPL-3.0-or-later
// Porte de src/core/fingerprinting/communication.rs do SongRec (GPL-3.0).
// API NÃO OFICIAL do Shazam: pode mudar ou ser bloqueada sem aviso.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'signature.dart';

class ShazamRateLimited implements Exception {
  @override
  String toString() => 'Shazam: limite de requisições atingido (HTTP 429)';
}

/// Resultado resumido de um reconhecimento.
class ShazamResult {
  ShazamResult(this.httpStatus, this.json, this.elapsed);

  final int httpStatus;
  final Map<String, Object?> json;
  final Duration elapsed;

  Map<String, Object?>? get _track => json['track'] as Map<String, Object?>?;
  bool get matched => (json['matches'] as List?)?.isNotEmpty == true && _track != null;
  String? get title => _track?['title'] as String?;
  String? get artist => _track?['subtitle'] as String?;
  String? get isrc => _track?['isrc'] as String?;
  String? get genre => ((_track?['genres'] as Map?)?['primary']) as String?;
  String? get coverUrl => ((_track?['images'] as Map?)?['coverarthq']) as String?;

  /// Metadados da seção "SONG" (Album, Label, Released...).
  Map<String, String> get songMetadata {
    final out = <String, String>{};
    for (final s in (_track?['sections'] as List?) ?? const []) {
      if (s is Map && s['type'] == 'SONG') {
        for (final m in (s['metadata'] as List?) ?? const []) {
          if (m is Map && m['title'] is String && m['text'] is String) {
            out[m['title'] as String] = m['text'] as String;
          }
        }
      }
    }
    return out;
  }

  /// Posição (s) dentro da música onde o trecho foi encontrado.
  double? get offsetSeconds {
    final m = (json['matches'] as List?)?.cast<Map<String, Object?>>();
    if (m == null || m.isEmpty) return null;
    return (m.first['offset'] as num?)?.toDouble();
  }

  /// Alguns campos que o Shazam devolve para links externos.
  List<String> get providers => [
        for (final p in (((_track?['hub'] as Map?)?['providers']) as List?) ?? const [])
          if (p is Map && p['type'] is String) p['type'] as String,
      ];
}

const _userAgents = [
  'Dalvik/2.1.0 (Linux; U; Android 5.0.2; VS980 4G Build/LRX22G)',
  'Dalvik/1.6.0 (Linux; U; Android 4.4.2; SM-T210 Build/KOT49H)',
  'Dalvik/2.1.0 (Linux; U; Android 5.1.1; SM-P905V Build/LMY47X)',
  'Dalvik/1.6.0 (Linux; U; Android 4.4.4; SM-G360H Build/KTU84P)',
  'Dalvik/2.1.0 (Linux; U; Android 5.0.2; SM-S920L Build/LRX22G)',
];

String _uuidV4(Random r) {
  final b = List<int>.generate(16, (_) => r.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

/// Envia a assinatura ao Shazam. A localização enviada é fixa (a mesma do
/// SongRec), não a do usuário.
Future<ShazamResult> recognize(DecodedSignature sig, {HttpClient? client}) async {
  final rnd = Random.secure();
  final ts = DateTime.now().millisecondsSinceEpoch;
  final body = jsonEncode({
    'geolocation': {'altitude': 300, 'latitude': 45, 'longitude': 2},
    'signature': {
      'samplems': (sig.numberSamples / sig.sampleRateHz * 1000).truncate(),
      'timestamp': ts,
      'uri': sig.encodeToUri(),
    },
    'timestamp': ts,
    'timezone': 'Europe/Paris',
  });
  final url = Uri.parse('https://amp.shazam.com/discovery/v5/en/US/android/-/tag/'
      '${_uuidV4(rnd).toUpperCase()}/${_uuidV4(rnd)}'
      '?sync=true&webv3=true&sampling=true&connected=&shazamapiversion=v3&sharehub=true&video=v3');
  final http = client ?? HttpClient();
  final sw = Stopwatch()..start();
  try {
    final req = await http.postUrl(url).timeout(const Duration(seconds: 20));
    req.headers
      ..set(HttpHeaders.userAgentHeader, _userAgents[rnd.nextInt(_userAgents.length)])
      ..set('Content-Language', 'en_US')
      ..contentType = ContentType.json;
    req.write(body);
    final resp = await req.close().timeout(const Duration(seconds: 20));
    final text = await resp.transform(utf8.decoder).join();
    if (resp.statusCode == 429) throw ShazamRateLimited();
    final json = text.isEmpty ? <String, Object?>{} : (jsonDecode(text) as Map).cast<String, Object?>();
    return ShazamResult(resp.statusCode, json, sw.elapsed);
  } finally {
    if (client == null) http.close();
  }
}

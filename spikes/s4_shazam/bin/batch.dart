// SPDX-License-Identifier: GPL-3.0-or-later
// Roda os casos do S4: gera a assinatura de cada trecho e consulta o Shazam.
// Uso: dart run bin/batch.dart [cases.json] [results.json] [--sem-rede]
import 'dart:convert';
import 'dart:io';

import 'package:s4_shazam/s4_shazam.dart';

Future<void> main(List<String> argv) async {
  final offline = argv.contains('--sem-rede');
  final args = argv.where((a) => !a.startsWith('--')).toList();
  final tmp = '${Platform.environment['USERPROFILE'] ?? '.'}\\develop\\tmp\\s4-media';
  final manifest = args.isNotEmpty ? args[0] : '$tmp\\cases.json';
  final outPath = args.length > 1 ? args[1] : '$tmp\\results.json';
  final cases = (jsonDecode(File(manifest).readAsStringSync()) as List).cast<Map<String, Object?>>();
  final results = <Map<String, Object?>>[];
  final http = HttpClient();
  var sampleSaved = false;

  for (final c in cases) {
    final id = c['id'] as String;
    final expect = c['expectTitle'] as String?;
    final r = <String, Object?>{'id': id, 'expectTitle': expect};
    try {
      final pcm = readWav16kMono(c['file'] as String);
      final sw = Stopwatch()..start();
      final sig = SignatureGenerator.fromSamples(pcm);
      r['genMs'] = sw.elapsedMicroseconds / 1000;
      r['seconds'] = pcm.length / 16000;
      r['peaksPerBand'] = [for (final b in sig.peaksByBand) b.length];
      r['sigBytes'] = sig.encodeToBinary().length;
      if (!offline) {
        final res = await recognize(sig, client: http);
        r['http'] = res.httpStatus;
        r['respMs'] = res.elapsed.inMilliseconds;
        r['matched'] = res.matched;
        r['title'] = res.title;
        r['artist'] = res.artist;
        r['offsetSec'] = res.offsetSeconds;
        r['meta'] = res.songMetadata;
        r['isrc'] = res.isrc;
        r['genre'] = res.genre;
        r['hasCover'] = res.coverUrl != null;
        r['providers'] = res.providers;
        r['correct'] = expect == null
            ? !res.matched
            : res.matched && (res.title ?? '').toLowerCase().contains(expect.toLowerCase());
        if (res.matched && !sampleSaved) {
          File(outPath.replaceAll('results.json', 'resposta_exemplo.json'))
              .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(res.json));
          sampleSaved = true;
        }
      }
    } on ShazamRateLimited catch (e) {
      r['error'] = '$e';
      results.add(r);
      stdout.writeln(_line(r));
      break;
    } catch (e) {
      r['error'] = '$e';
    }
    results.add(r);
    stdout.writeln(_line(r));
    if (!offline) await Future<void>.delayed(const Duration(seconds: 3));
  }
  http.close();
  File(outPath).writeAsStringSync(const JsonEncoder.withIndent('  ').convert(results));
  if (!offline) {
    final ok = results.where((r) => r['correct'] == true).length;
    stdout.writeln('ACERTOS: $ok de ${results.length}');
  }
}

String _line(Map<String, Object?> r) {
  final gen = (r['genMs'] as num?)?.toStringAsFixed(0);
  if (r['error'] != null) return '${r['id']}: ERRO ${r['error']}';
  if (!r.containsKey('matched')) return '${r['id']}: assinatura em $gen ms, picos ${r['peaksPerBand']}, ${r['sigBytes']} bytes';
  final ok = r['correct'] == true ? 'OK ' : 'XX ';
  final what = r['matched'] == true ? '${r['artist']} - ${r['title']} (no trecho ${r['offsetSec']} s)' : 'sem resultado';
  return '$ok${r['id']}: $what | assinatura $gen ms, resposta ${r['respMs']} ms, HTTP ${r['http']}';
}

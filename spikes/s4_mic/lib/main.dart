// SPDX-License-Identifier: GPL-3.0-or-later
// Spike S4 com microfone real: o celular grava pelo microfone, gera a assinatura do
// Shazam em Dart (pacote s4_shazam, porte do SongRec) e consulta o Shazam.
//
//   --mode=record --id=… --secs=12 --source=voice|mic|unprocessed [--expect=Titulo_com_sublinhados]
//       grava, reconhece, salva <out>/<id>.wav e <out>/<id>.json e fecha.
//   --mode=play --file=… --offset=60 --secs=18
//       toca um trecho pelo alto-falante (para o PC gravar) e fecha.
//   sem --mode: tela com um botão para reconhecer na hora.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:s4_shazam/s4_shazam.dart';

const _audio = MethodChannel('s4/audio');

String? argValue(List<String> args, String name) {
  final prefix = '--$name=';
  for (final a in args) {
    if (a.startsWith(prefix)) return a.substring(prefix.length);
  }
  return null;
}

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final out = argValue(args, 'out') ?? '.';
  switch (argValue(args, 'mode')) {
    case 'record':
      await _recordCase(args, out);
      exit(0);
    case 'play':
      final secs = int.tryParse(argValue(args, 'secs') ?? '') ?? 18;
      try {
        await _audio.invokeMethod<bool>('play', {
          'path': argValue(args, 'file') ?? '',
          'offsetMs': ((double.tryParse(argValue(args, 'offset') ?? '') ?? 0) * 1000).round(),
          'seconds': secs,
        });
        await Future<void>.delayed(Duration(seconds: secs));
      } catch (e) {
        File('$out/play_erro.txt').writeAsStringSync('$e');
      }
      exit(0);
  }
  runApp(const MicApp());
}

/// Um caso do teste automático: grava, reconhece e grava o JSON (renomeado no fim,
/// para o PC só enxergar o arquivo completo).
Future<void> _recordCase(List<String> args, String out) async {
  final id = argValue(args, 'id') ?? 'caso';
  final expect = argValue(args, 'expect')?.replaceAll('_', ' ');
  final json = File('$out/$id.json');
  if (json.existsSync()) json.deleteSync();
  final r = <String, Object?>{'id': id, 'expectTitle': expect};
  final http = HttpClient();
  try {
    r.addAll(await recognizeFromMic(
      seconds: int.tryParse(argValue(args, 'secs') ?? '') ?? 12,
      source: argValue(args, 'source') ?? 'voice',
      http: http,
      wavPath: '$out/$id.wav',
    ));
  } catch (e) {
    r['error'] = '$e';
  }
  http.close(force: true);
  final matched = r['matched'] == true;
  final title = (r['title'] as String? ?? '').toLowerCase();
  r['correct'] = expect == null ? !matched : matched && title.contains(expect.toLowerCase());
  File('$out/$id.json.tmp')
    ..writeAsStringSync(const JsonEncoder.withIndent('  ').convert(r))
    ..renameSync(json.path);
}

/// Grava [seconds] segundos pelo microfone, gera a assinatura e consulta o Shazam.
Future<Map<String, Object?>> recognizeFromMic({
  required int seconds,
  required String source,
  HttpClient? http,
  String? wavPath,
}) async {
  final r = <String, Object?>{'source': source, 'seconds': seconds};
  final rec = await _audio.invokeMapMethod<String, Object?>('record', {'seconds': seconds, 'source': source});
  final bytes = rec!['pcm']! as Uint8List;
  final view = ByteData.sublistView(bytes);
  final pcm = Int16List(bytes.length ~/ 2);
  for (var i = 0; i < pcm.length; i++) {
    pcm[i] = view.getInt16(i * 2, Endian.little);
  }
  r['recordMs'] = rec['ms'];
  r['unprocessedSupported'] = rec['unprocessedSupported'];
  r.addAll(_levels(pcm));
  if (wavPath != null) _writeWav(wavPath, bytes, 16000);

  final sw = Stopwatch()..start();
  final sig = SignatureGenerator.fromSamples(pcm);
  r['genMs'] = sw.elapsedMicroseconds / 1000;
  r['peaksPerBand'] = [for (final b in sig.peaksByBand) b.length];

  final res = await recognize(sig, client: http);
  r['http'] = res.httpStatus;
  r['respMs'] = res.elapsed.inMilliseconds;
  r['matched'] = res.matched;
  r['title'] = res.title;
  r['artist'] = res.artist;
  r['offsetSec'] = res.offsetSeconds;
  r['isrc'] = res.isrc;
  return r;
}

/// Nível da gravação em dBFS (RMS e pico).
Map<String, Object?> _levels(Int16List pcm) {
  var sum = 0.0;
  var peak = 0;
  for (final s in pcm) {
    sum += s * s;
    if (s.abs() > peak) peak = s.abs();
  }
  double db(double v) => v <= 0 ? -120 : 20 * math.log(v / 32768) / math.ln10;
  return {
    'rmsDb': double.parse(db(math.sqrt(sum / pcm.length)).toStringAsFixed(1)),
    'peakDb': double.parse(db(peak.toDouble()).toStringAsFixed(1)),
  };
}

void _writeWav(String path, Uint8List pcmBytes, int rate) {
  final h = ByteData(44);
  void tag(int o, String s) {
    for (var i = 0; i < 4; i++) {
      h.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  h.setUint32(4, 36 + pcmBytes.length, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  h.setUint32(16, 16, Endian.little);
  h.setUint16(20, 1, Endian.little); // PCM
  h.setUint16(22, 1, Endian.little); // mono
  h.setUint32(24, rate, Endian.little);
  h.setUint32(28, rate * 2, Endian.little);
  h.setUint16(32, 2, Endian.little);
  h.setUint16(34, 16, Endian.little);
  tag(36, 'data');
  h.setUint32(40, pcmBytes.length, Endian.little);
  final f = File(path).openSync(mode: FileMode.write);
  f.writeFromSync(h.buffer.asUint8List());
  f.writeFromSync(pcmBytes);
  f.closeSync();
}

// ---------------------------------------------------------------- interface

class MicApp extends StatelessWidget {
  const MicApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SoundMix S4',
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark),
        home: const MicPage(),
      );
}

class MicPage extends StatefulWidget {
  const MicPage({super.key});

  @override
  State<MicPage> createState() => _MicPageState();
}

class _MicPageState extends State<MicPage> {
  String _source = 'voice';
  bool _busy = false;
  final _results = <Map<String, Object?>>[];

  Future<void> _listen() async {
    setState(() => _busy = true);
    Map<String, Object?> r;
    try {
      r = await recognizeFromMic(seconds: 12, source: _source);
    } catch (e) {
      r = {'error': '$e', 'source': _source};
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _results.insert(0, r);
    });
  }

  String _subtitle(Map<String, Object?> r) => [
        'fonte ${r['source']}',
        if (r['rmsDb'] != null) '${r['rmsDb']} dBFS',
        if (r['genMs'] != null) 'assinatura ${(r['genMs'] as num).round()} ms',
        if (r['respMs'] != null) 'Shazam ${r['respMs']} ms',
        if (r['offsetSec'] != null) 'aos ${r['offsetSec']} s da música',
      ].join(' · ');

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('SoundMix S4 — reconhecer')),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  DropdownButton<String>(
                    value: _source,
                    items: const [
                      DropdownMenuItem(value: 'voice', child: Text('Reconhecimento de voz')),
                      DropdownMenuItem(value: 'mic', child: Text('Microfone padrão')),
                      DropdownMenuItem(value: 'unprocessed', child: Text('Sem processamento')),
                    ],
                    onChanged: _busy ? null : (v) => setState(() => _source = v ?? 'voice'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _busy ? null : _listen,
                    child: Text(_busy ? 'Ouvindo…' : 'Ouvir 12 s'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _results.length,
                itemBuilder: (c, i) {
                  final r = _results[i];
                  final title = r['matched'] == true
                      ? '${r['title']} — ${r['artist']}'
                      : (r['error'] as String?) ?? 'Nada reconhecido';
                  return ListTile(title: Text(title), subtitle: Text(_subtitle(r)));
                },
              ),
            ),
          ],
        ),
      );
}

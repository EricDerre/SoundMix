// SPDX-License-Identifier: GPL-3.0-or-later
// Spike S3 — motor mpv_audio_kit.
//
// Sem argumentos: abre uma tela com visualizador (FFT) e EQ para ouvir.
// Com --mode=all|formats|gapless|eq|fft|cpu|smtc: roda os testes
// automáticos do pacote s3_harness, grava o JSON em --out e fecha.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';
import 'package:s3_harness/s3_harness.dart';

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  MpvAudioKit.ensureInitialized();
  final opts = parseS3Args(args);
  if (opts != null) {
    final adapter = MpvAudioKitAdapter();
    await runS3(adapter, opts);
    await adapter.dispose();
    exit(0);
  }
  runApp(const DemoApp());
}

String _uri(String path) => Uri.file(path).toString();

class MpvAudioKitAdapter extends EngineAdapter {
  late final Player _p;
  final _errors = <String>[];
  Duration _duration = Duration.zero;

  @override
  String get name => 'mpv_audio_kit';

  @override
  List<String> get errors => _errors;

  @override
  Future<void> init() async {
    _p = Player(configuration: const PlayerConfiguration(resumePlayback: false));
    await _p.initialized;
    _p.stream.error.listen((e) => _errors.add('$e'));
    _p.stream.duration.listen((d) => _duration = d);
  }

  @override
  Future<void> setOutput(String driver, {String? pcmFile}) async {
    if (pcmFile != null) {
      await _p.setRawProperty('ao-pcm-file', pcmFile);
      await _p.setRawProperty('ao-pcm-waveheader', 'yes');
    }
    final lowLatency = driver == 'device-lowlat';
    // Economia de energia (teste de bateria): AAudio "power-saving", que no Android usa o
    // caminho de buffer grande do sistema, com menos acordadas do processador.
    final powerSave = driver == 'device-powersave';
    final device = Platform.isAndroid ? 'aaudio' : 'wasapi';
    // Modo de baixa latência: buffer pequeno (e AAudio "low-latency" no Android)
    // para ver se o espectro sai mais vezes por segundo.
    await _p.setAudioBuffer(Duration(milliseconds: lowLatency ? 50 : 200));
    if (Platform.isAndroid) {
      await _tryRaw('aaudio-performance-mode',
          lowLatency ? 'low-latency' : (powerSave ? 'power-saving' : 'none'));
    }
    if (driver == 'device-muted' || lowLatency) {
      // Saída real (WASAPI no Windows, AAudio no Android), mas sem som:
      // volume 0 e, onde o driver deixar, a sessão de áudio do app muda.
      await _p.setVolume(0);
      await _trySystemMute(true);
      await _p.setAudioDriver(device);
    } else {
      await _p.setVolume(100);
      await _trySystemMute(false);
      await _p.setAudioDriver(powerSave ? device : driver);
    }
  }

  Future<void> _tryRaw(String name, String value) async {
    try {
      await _p.setRawProperty(name, value);
    } catch (err) {
      _errors.add('$name=$value não aceito: $err');
    }
  }

  Future<void> _trySystemMute(bool on) async {
    try {
      await _p.setSystemMute(on);
    } catch (err) {
      _errors.add('setSystemMute($on) não suportado: $err');
    }
  }

  @override
  Future<void> setLoopFile(bool on) => _p.setLoop(on ? Loop.file : Loop.off);

  @override
  Future<void> setGapless(bool on) => _p.setGapless(on ? Gapless.yes : Gapless.no);

  List<Media> _medias(List<String> paths) => [for (final x in paths) Media(_uri(x))];

  @override
  Future<void> start(List<String> paths) => _p.openAll(_medias(paths), play: true);

  @override
  Future<void> playAndWait(List<String> paths, {required Duration timeout}) async {
    final done = Completer<void>();
    var started = false;
    final subs = <StreamSubscription<Object?>>[
      _p.stream.playing.listen((v) {
        if (v) started = true;
      }),
      _p.stream.position.listen((d) {
        if (d > Duration.zero) started = true;
      }),
      _p.stream.completed.listen((v) {
        if (!v) started = true;
        if (v && started && !done.isCompleted) done.complete();
      }),
    ];
    try {
      await _p.openAll(_medias(paths), play: true);
      await done.future.timeout(timeout);
    } finally {
      for (final s in subs) {
        await s.cancel();
      }
    }
  }

  @override
  Stream<Duration> get positionStream => _p.stream.position;

  @override
  Duration get currentDuration => _duration;

  @override
  Future<void> stop() => _p.stop();

  @override
  Future<void> setEqGain(double db) => _p.setAudioEffects([
        EqualizerEffect(frequency: 100, width: 1, widthType: EqualizerWidthType.q, gain: db),
      ]);

  @override
  Future<void> clearEq() => _p.setAudioEffects(const []);

  @override
  Stream<List<double>>? get fftStream => _p.stream.fft.map((f) => List<double>.of(f.bands));

  @override
  Future<bool> setFftInterval(Duration interval) async {
    _p.setSpectrum(SpectrumSettings(bandCount: 64, emitInterval: interval));
    return true;
  }

  @override
  Future<bool> setMediaSession(String title, String artist) async {
    await _p.setMediaSession(
        MediaSession(title: title, artist: artist, album: 'Spike S3', appName: 'SoundMix S3'));
    return true;
  }

  @override
  Future<void> dispose() => _p.dispose();
}

// ---------------------------------------------------------------- interface

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SoundMix S3 — mpv_audio_kit',
        theme: ThemeData(
            colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark, useMaterial3: true),
        home: const DemoPage(),
      );
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  final _player = Player(configuration: const PlayerConfiguration(resumePlayback: false));
  final _files = <File>[];
  final _subs = <StreamSubscription<Object?>>[];
  List<double> _bands = const [];
  Duration _pos = Duration.zero, _dur = Duration.zero;
  bool _playing = false;
  double _bass = 0, _treble = 0;
  int _current = -1;

  @override
  void initState() {
    super.initState();
    final dir = Directory(Platform.isAndroid
        ? '/storage/emulated/0/Android/data/dev.soundmix.spike.s3_mpv_audio_kit/files/s3-media'
        : devTmp('s3-media'));
    if (dir.existsSync()) {
      final audio = RegExp(r'\.(opus|webm|m4a|flac|mp3)$');
      _files.addAll(dir
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => audio.hasMatch(f.path) && !f.path.contains('gapless')));
      _files.sort((a, b) => a.path.compareTo(b.path));
    }
    _subs
      ..add(_player.stream.fft.listen((f) => setState(() => _bands = List<double>.of(f.bands))))
      ..add(_player.stream.position.listen((d) => setState(() => _pos = d)))
      ..add(_player.stream.duration.listen((d) => setState(() => _dur = d)))
      ..add(_player.stream.playing.listen((p) => setState(() => _playing = p)));
    _player.setMediaSession(MediaSession(appName: 'SoundMix S3'));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  Future<void> _play(int i) async {
    setState(() => _current = i);
    await _player.open(Media(_uri(_files[i].path)), play: true);
  }

  Future<void> _applyEq() => _player.setAudioEffects([
        EqualizerEffect(frequency: 100, width: 1, widthType: EqualizerWidthType.q, gain: _bass),
        EqualizerEffect(frequency: 8000, width: 1, widthType: EqualizerWidthType.q, gain: _treble),
      ]);

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = _dur.inMilliseconds == 0 ? 0.0 : _pos.inMilliseconds / _dur.inMilliseconds;
    return Scaffold(
      appBar: AppBar(title: const Text('mpv_audio_kit — visualizador e EQ')),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CustomPaint(
                painter: BarsPainter(_bands, scheme.primary),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          LinearProgressIndicator(value: progress.clamp(0.0, 1.0)),
          Row(
            children: [
              IconButton(
                icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                onPressed: () => _playing ? _player.pause() : _player.play(),
              ),
              Text('${_fmt(_pos)} / ${_fmt(_dur)}'),
            ],
          ),
          _eqSlider('Graves (100 Hz)', _bass, (v) => _bass = v),
          _eqSlider('Agudos (8 kHz)', _treble, (v) => _treble = v),
          Expanded(
            flex: 3,
            child: ListView.builder(
              itemCount: _files.length,
              itemBuilder: (c, i) => ListTile(
                dense: true,
                selected: i == _current,
                title: Text(_files[i].path.split(r'\').skip(6).join(' / ')),
                onTap: () => _play(i),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _eqSlider(String label, double value, void Function(double) set) => Row(
        children: [
          SizedBox(width: 140, child: Text(label)),
          Expanded(
            child: Slider(
              min: -12,
              max: 12,
              divisions: 48,
              value: value,
              label: '${value.toStringAsFixed(1)} dB',
              onChanged: (v) {
                setState(() => set(v));
                _applyEq();
              },
            ),
          ),
        ],
      );
}

class BarsPainter extends CustomPainter {
  BarsPainter(this.bands, this.color);
  final List<double> bands;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (bands.isEmpty) return;
    final w = size.width / bands.length;
    final paint = Paint()..color = color;
    for (var i = 0; i < bands.length; i++) {
      final h = bands[i].clamp(0.0, 1.0) * size.height;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(i * w + 1, size.height - h, w - 2, h), const Radius.circular(2)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(BarsPainter oldDelegate) => oldDelegate.bands != bands;
}

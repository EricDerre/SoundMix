// SPDX-License-Identifier: GPL-3.0-or-later
// Spike S7 — tela de bloqueio própria do SoundMix (Android).
//
// main(): engine principal. Toca a faixa de teste em loop (mpv_audio_kit, volume
// quase inaudível) e repassa a FFT para quem pedir, pelo IsolateNameServer.
// lockMain(): engine da tela de bloqueio, derivada da principal pelo Kotlin
// (FlutterEngineGroup). Recebe as barras só enquanto está visível.
import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show FrameTiming, IsolateNameServer;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';

const kRelayPort = 's7_fft_relay';
const kBands = 32;

/// Acrescenta linhas ao s7.log (o mesmo arquivo do Kotlin), com hora em ms.
class S7Log {
  S7Log(List<String> args, this.tag) : _file = _logFile(args);

  final File? _file;
  final String tag;

  static File? _logFile(List<String> args) {
    final path = argValue(args, 'log');
    return path == null ? null : File(path);
  }

  void call(String msg) {
    final line = '${DateTime.now().millisecondsSinceEpoch} [$tag] $msg\n';
    try {
      _file?.writeAsStringSync(line, mode: FileMode.append, flush: true);
    } catch (_) {}
  }
}

String? argValue(List<String> args, String name) {
  final prefix = '--$name=';
  for (final a in args) {
    if (a.startsWith(prefix)) return a.substring(prefix.length);
  }
  return null;
}

// ------------------------------------------------------------ engine principal

Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  MpvAudioKit.ensureInitialized();
  final log = S7Log(args, 'dart');
  final player = Player(configuration: const PlayerConfiguration(resumePlayback: false));
  final relay = FftRelay(player, log)..start();
  runApp(MainApp(relay: relay));
  final media = argValue(args, 'media');
  if (media != null) await _play(player, media, log);
}

Future<void> _play(Player p, String path, S7Log log) async {
  try {
    await p.initialized;
    p.stream.error.listen((e) => log('player: erro $e'));
    // Volume 10% = -60 dB (o mpv usa curva cúbica): quase inaudível, mas a FFT,
    // calculada depois do volume, ainda tem sinal. A faixa de dB desce junto.
    await p.setVolume(10);
    await p.setAudioBuffer(const Duration(milliseconds: 50));
    await p.setRawProperty('aaudio-performance-mode', 'low-latency');
    await p.setAudioDriver('aaudio');
    p.setSpectrum(const SpectrumSettings(
      bandCount: kBands,
      emitInterval: Duration(milliseconds: 16),
      minDb: -160,
      maxDb: -90,
    ));
    await p.setLoop(Loop.file);
    await p.setMediaSession(MediaSession(
        title: 'Fade (teste S7)', artist: 'Alan Walker', album: 'Spike S7', appName: 'SoundMix S7'));
    await p.open(Media(Uri.file(path).toString()), play: true);
    log('player: tocando $path');
  } catch (e) {
    log('player: falhou $e');
  }
}

/// Repassa os quadros da FFT para as telas inscritas (outras engines/isolates).
/// A FFT só fica ligada enquanto houver alguma tela inscrita.
class FftRelay {
  FftRelay(this.player, this.log);

  final Player player;
  final S7Log log;
  final subscribers = ValueNotifier<int>(0);
  final _port = ReceivePort();
  final _subs = <SendPort>{};
  StreamSubscription<FftFrame>? _fft;
  Timer? _stats;
  int _frames = 0;
  double _peak = 0;

  void start() {
    IsolateNameServer.removePortNameMapping(kRelayPort);
    IsolateNameServer.registerPortWithName(_port.sendPort, kRelayPort);
    _port.listen((msg) {
      if (msg is! List || msg.length != 2 || msg[1] is! SendPort) return;
      final port = msg[1] as SendPort;
      if (msg[0] == 'sub') {
        _subs.add(port);
        port.send(const ['meta', 'Fade (teste S7)', 'Alan Walker']);
      } else {
        _subs.remove(port);
      }
      subscribers.value = _subs.length;
      _update();
    });
  }

  void _update() {
    if (_subs.isNotEmpty && _fft == null) {
      _fft = player.stream.fft.listen(_onFrame);
      _stats = Timer.periodic(const Duration(seconds: 1), (_) {
        log('relay: $_frames quadros FFT/s, pico ${_peak.toStringAsFixed(2)}, ${_subs.length} tela(s)');
        _frames = 0;
        _peak = 0;
      });
      log('relay: FFT ligada');
    } else if (_subs.isEmpty && _fft != null) {
      _fft!.cancel();
      _fft = null;
      _stats?.cancel();
      _stats = null;
      log('relay: FFT desligada');
    }
  }

  void _onFrame(FftFrame f) {
    _frames++;
    final bands = f.bands;
    for (final v in bands) {
      if (v > _peak) _peak = v;
    }
    for (final s in _subs) {
      s.send(bands);
    }
  }
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, required this.relay});

  final FftRelay relay;

  static const _channel = MethodChannel('s7/main');

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SoundMix S7',
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark),
        home: Scaffold(
          appBar: AppBar(title: const Text('SoundMix S7 — tela de bloqueio')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Os cenários rodam pelo adb (tool/run_case.sh). '
                    'O botão abaixo abre a tela de bloqueio na hora.'),
                const SizedBox(height: 16),
                FutureBuilder<String?>(
                  future: _channel.invokeMethod<String>('status'),
                  builder: (c, s) => Text(s.data ?? '…'),
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder<int>(
                  valueListenable: relay.subscribers,
                  builder: (c, n, _) => Text('Telas recebendo o visualizador: $n'),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => _channel.invokeMethod<void>('showLock'),
                  child: const Text('Mostrar a tela de bloqueio agora'),
                ),
              ],
            ),
          ),
        ),
      );
}

// ------------------------------------------------------ engine da tela de bloqueio

@pragma('vm:entry-point')
void lockMain(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  final log = S7Log(args, 'lock');
  log('lockMain iniciou');
  runApp(LockApp(log: log));
}

class LockApp extends StatelessWidget {
  const LockApp({super.key, required this.log});

  final S7Log log;

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark),
        home: LockPage(log: log),
      );
}

class LockPage extends StatefulWidget {
  const LockPage({super.key, required this.log});

  final S7Log log;

  @override
  State<LockPage> createState() => _LockPageState();
}

class _LockPageState extends State<LockPage> {
  static const _channel = MethodChannel('s7/lock');
  final _bands = ValueNotifier<Float32List>(Float32List(kBands));
  final _agc = Agc();
  final _port = ReceivePort();
  late final AppLifecycleListener _life;
  Timer? _clock, _stats;
  DateTime _now = DateTime.now();
  String _title = '—', _artist = '';
  bool _subscribed = false;
  int _frames = 0, _ffts = 0;

  @override
  void initState() {
    super.initState();
    _port.listen((m) {
      if (m is Float32List) {
        _ffts++;
        _bands.value = m;
      } else if (m is List && m.length == 3 && m[0] == 'meta') {
        setState(() {
          _title = m[1] as String;
          _artist = m[2] as String;
        });
      }
    });
    _life = AppLifecycleListener(onStateChange: _onState);
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_subscribed) setState(() => _now = DateTime.now());
    });
    _stats = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_subscribed) widget.log('tela flutter: $_frames quadros/s, $_ffts FFT/s');
      _frames = 0;
      _ffts = 0;
    });
    final state = SchedulerBinding.instance.lifecycleState;
    if (state != null) _onState(state);
  }

  void _onTimings(List<FrameTiming> timings) => _frames += timings.length;

  void _onState(AppLifecycleState s) {
    widget.log('ciclo de vida: ${s.name}');
    if (s == AppLifecycleState.resumed) {
      _subscribe(true);
    } else if (s != AppLifecycleState.inactive) {
      _subscribe(false);
    }
  }

  void _subscribe(bool on) {
    if (on == _subscribed) return;
    final relay = IsolateNameServer.lookupPortByName(kRelayPort);
    if (relay == null) {
      widget.log('relay do player não encontrado');
      return;
    }
    relay.send([on ? 'sub' : 'unsub', _port.sendPort]);
    _subscribed = on;
    if (on) setState(() => _now = DateTime.now());
    widget.log(on ? 'inscrita no visualizador' : 'saiu do visualizador');
  }

  @override
  void dispose() {
    _subscribe(false);
    _life.dispose();
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    _clock?.cancel();
    _stats?.cancel();
    _port.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hh = _now.hour.toString().padLeft(2, '0');
    final mm = _now.minute.toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
          child: Column(
            children: [
              Text('$hh:$mm',
                  style: const TextStyle(fontSize: 80, fontWeight: FontWeight.w300, color: Colors.white)),
              Text(_date(_now), style: const TextStyle(fontSize: 18, color: Colors.white70)),
              const SizedBox(height: 32),
              Text(_title, style: const TextStyle(fontSize: 22, color: Colors.white)),
              Text('$_artist · tela Flutter (teste S7)', style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              Expanded(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: BarsPainter(_bands, _agc, Theme.of(context).colorScheme.primary),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => _channel.invokeMethod<void>('unlock'),
                  child: const Text('Desbloquear'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _date(DateTime t) {
  const days = ['segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo'];
  const months = [
    'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', //
    'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
  ];
  return '${days[t.weekday - 1]}, ${t.day} de ${months[t.month - 1]}';
}

/// Ganho automático das barras: segue o pico recente (o volume de teste é baixo).
class Agc {
  double level = 0.3;
}

class BarsPainter extends CustomPainter {
  BarsPainter(this.bands, this.agc, this.color) : super(repaint: bands);

  final ValueNotifier<Float32List> bands;
  final Agc agc;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final b = bands.value;
    if (b.isEmpty) return;
    var peak = 0.0;
    for (final v in b) {
      if (v > peak) peak = v;
    }
    agc.level = (peak > agc.level ? peak : agc.level * 0.995).clamp(0.05, 1.0);
    final w = size.width / b.length;
    final paint = Paint()..color = color;
    for (var i = 0; i < b.length; i++) {
      final h = (b[i] / agc.level).clamp(0.02, 1.0) * size.height;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(i * w + 2, size.height - h, w - 4, h), const Radius.circular(3)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(BarsPainter oldDelegate) => oldDelegate.color != color;
}

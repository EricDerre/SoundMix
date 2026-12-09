// SPDX-License-Identifier: GPL-3.0-or-later
// SoundMix — player de música grátis, sem anúncios e offline-first.
//
// No Android, este main() roda quando o processo nasce (SoundMixApplication.kt),
// num motor do Flutter que sobrevive à tela: a música continua depois do
// "Voltar" ou de tirar o app dos recentes.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';

import 'app/app.dart';
import 'core/audio/mpv_audio_engine.dart';
import 'core/audio/mpv_loudness_analyzer.dart';
import 'core/diagnostics/dev_knobs.dart';
import 'core/diagnostics/frame_stats.dart';
import 'core/db/app_database.dart';
import 'core/playback/leveler.dart';
import 'core/playback/queue_player.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MpvAudioKit.ensureInitialized();
  final db = AppDatabase.open();
  final buffer = DevKnobs.audioBuffer();
  if (buffer != null) debugPrint('SoundMix: buffer de áudio ${buffer.inMilliseconds} ms (chave de desenvolvimento)');
  final format = DevKnobs.audioFormat();
  if (format != null) debugPrint('SoundMix: formato de saída $format (chave de desenvolvimento)');
  final engine = await MpvAudioEngine.create(
    audioBuffer: buffer ?? MpvAudioEngine.defaultAudioBuffer,
    audioFormat: format,
  );
  // Retoma a última fila, pausada no ponto em que parou.
  final queue = QueuePlayer(engine: engine, db: db);
  await queue.init();
  // Nivelamento de volume: mede a loudness com um segundo mpv, mudo. O resto
  // da biblioteca só é medido com o app na tela (bateria).
  final leveler = Leveler(
    engine: engine,
    db: db,
    analyzer: MpvLoudnessAnalyzer(),
    queue: queue,
    libraryAllowed: () => isOnScreen(WidgetsBinding.instance.lifecycleState),
  );
  await leveler.init();
  AppLifecycleListener(onStateChange: (_) => leveler.pump());
  // O app pode já estar na tela antes de o ouvinte existir (no Android, o
  // motor nasce com o processo e a tela abre enquanto o banco carrega): sem
  // uma mudança de estado, a medição da biblioteca não começaria.
  leveler.pump();
  runApp(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      audioEngineProvider.overrideWithValue(engine),
      queuePlayerProvider.overrideWithValue(queue),
      levelerProvider.overrideWithValue(leveler),
    ],
    child: const SoundMixApp(),
  ));
  FrameStats.install();
}

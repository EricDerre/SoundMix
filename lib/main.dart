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
import 'core/diagnostics/frame_stats.dart';
import 'core/db/app_database.dart';
import 'core/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MpvAudioKit.ensureInitialized();
  final db = AppDatabase.open();
  final engine = await MpvAudioEngine.create();
  runApp(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      audioEngineProvider.overrideWithValue(engine),
    ],
    child: const SoundMixApp(),
  ));
  FrameStats.install();
}

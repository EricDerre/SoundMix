// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/settings/settings_repository.dart';
import '../features/settings/settings_page.dart';
import 'home_shell.dart';

class SoundMixApp extends ConsumerWidget {
  const SoundMixApp({super.key});

  static ThemeData _theme(Brightness brightness) =>
      ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: brightness, useMaterial3: true);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(themeChoiceProvider).value ?? ThemeChoice.system;
    return MaterialApp(
      title: 'SoundMix',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: switch (choice) {
        ThemeChoice.system => ThemeMode.system,
        ThemeChoice.light => ThemeMode.light,
        ThemeChoice.dark => ThemeMode.dark,
      },
      home: const HomeShell(),
    );
  }
}

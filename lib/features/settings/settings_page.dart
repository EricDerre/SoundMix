// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/settings/settings_repository.dart';

/// A escolha de tema guardada no banco (o padrão segue o sistema).
final themeChoiceProvider = StreamProvider<ThemeChoice>((ref) => ref.watch(settingsProvider).watchTheme());

final _libraryFoldersProvider = FutureProvider<List<String>>((ref) => ref.watch(settingsProvider).libraryFolders());

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeChoiceProvider).value ?? ThemeChoice.system;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          const _Section('Aparência'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<ThemeChoice>(
              segments: const [
                ButtonSegment(value: ThemeChoice.system, label: Text('Sistema'), icon: Icon(Icons.brightness_auto)),
                ButtonSegment(value: ThemeChoice.light, label: Text('Claro'), icon: Icon(Icons.light_mode)),
                ButtonSegment(value: ThemeChoice.dark, label: Text('Escuro'), icon: Icon(Icons.dark_mode)),
              ],
              selected: {theme},
              onSelectionChanged: (s) => ref.read(settingsProvider).setTheme(s.first),
            ),
          ),
          if (!Platform.isAndroid) ...[
            const _Section('Biblioteca'),
            for (final folder in ref.watch(_libraryFoldersProvider).value ?? const <String>[])
              ListTile(leading: const Icon(Icons.folder_outlined), title: Text(folder)),
            const ListTile(
              dense: true,
              subtitle: Text('Escolher outras pastas chega na próxima etapa.'),
            ),
          ],
          const _Section('Sobre'),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('SoundMix'),
            subtitle: Text('Software livre (GPL-3.0-or-later), grátis e sem anúncios.'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
      );
}

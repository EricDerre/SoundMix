// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers.dart';
import '../../core/settings/settings_repository.dart';
import '../library/library_providers.dart';

/// A escolha de tema guardada no banco (o padrão segue o sistema).
final themeChoiceProvider = StreamProvider<ThemeChoice>((ref) => ref.watch(settingsProvider).watchTheme());

final _libraryFoldersProvider = FutureProvider<List<String>>((ref) => ref.watch(settingsProvider).libraryFolders());

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _setFolders(WidgetRef ref, List<String> folders) async {
    await ref.read(settingsProvider).setLibraryFolders(folders);
    ref.invalidate(_libraryFoldersProvider);
    await ref.read(scanControllerProvider.notifier).scan();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeChoiceProvider).value ?? ThemeChoice.system;
    final folders = ref.watch(_libraryFoldersProvider).value ?? const <String>[];
    final scanning = ref.watch(scanControllerProvider) is ScanRunning;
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
          const _Section('Biblioteca'),
          if (!Platform.isAndroid) ...[
            for (final folder in folders)
              ListTile(
                leading: const Icon(Icons.folder_outlined),
                title: Text(folder),
                trailing: IconButton(
                  tooltip: 'Tirar esta pasta',
                  icon: const Icon(Icons.close),
                  onPressed: scanning ? null : () => _setFolders(ref, [...folders]..remove(folder)),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.create_new_folder_outlined),
              title: const Text('Adicionar pasta'),
              enabled: !scanning,
              onTap: () async {
                final picked = await getDirectoryPath(confirmButtonText: 'Usar esta pasta');
                if (picked != null && !folders.contains(picked)) await _setFolders(ref, [...folders, picked]);
              },
            ),
          ],
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('Reler a biblioteca'),
            subtitle: const Text('Lê de novo as tags e as capas de todas as músicas.'),
            enabled: !scanning,
            onTap: () {
              ref.read(scanControllerProvider.notifier).rescanAll();
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Relendo a biblioteca. O progresso aparece na Biblioteca.')));
            },
          ),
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

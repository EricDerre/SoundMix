// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:material_ui/material_ui.dart';

import '../features/library/library_page.dart';
import '../features/player/mini_player.dart';
import '../features/settings/settings_page.dart';
import 'placeholder_page.dart';

/// Largura a partir da qual a navegação vai para a lateral (Windows, tablets).
const _wideLayout = 840.0;

typedef _Area = ({String label, IconData icon, IconData selectedIcon, Widget page});

final List<_Area> _areas = [
  (label: 'Biblioteca', icon: Icons.library_music_outlined, selectedIcon: Icons.library_music, page: const LibraryPage()),
  (
    label: 'Baixar',
    icon: Icons.download_outlined,
    selectedIcon: Icons.download,
    page: const PlaceholderPage(title: 'Baixar', icon: Icons.download, coming: 'Fase 2'),
  ),
  (
    label: 'Reconhecer',
    icon: Icons.graphic_eq_outlined,
    selectedIcon: Icons.graphic_eq,
    page: const PlaceholderPage(title: 'Reconhecer', icon: Icons.graphic_eq, coming: 'Fase 3'),
  ),
  (
    label: 'Studio',
    icon: Icons.tune_outlined,
    selectedIcon: Icons.tune,
    page: const PlaceholderPage(title: 'Studio', icon: Icons.tune, coming: 'Fase 4'),
  ),
  (label: 'Ajustes', icon: Icons.settings_outlined, selectedIcon: Icons.settings, page: const SettingsPage()),
];

/// A moldura do app: as áreas, a navegação entre elas e o mini-player embaixo.
/// As páginas ficam vivas ao trocar de área (a lista mantém a rolagem).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = Column(
      children: [
        Expanded(child: IndexedStack(index: _index, children: [for (final a in _areas) a.page])),
        const MiniPlayer(),
      ],
    );
    if (MediaQuery.sizeOf(context).width >= _wideLayout) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final a in _areas)
                  NavigationRailDestination(icon: Icon(a.icon), selectedIcon: Icon(a.selectedIcon), label: Text(a.label)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: pages),
          ],
        ),
      );
    }
    return Scaffold(
      body: pages,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (final a in _areas) NavigationDestination(icon: Icon(a.icon), selectedIcon: Icon(a.selectedIcon), label: a.label),
        ],
      ),
    );
  }
}

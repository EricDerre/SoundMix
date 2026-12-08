// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:material_ui/material_ui.dart';

import '../features/library/library_page.dart';
import '../features/player/mini_player.dart';
import '../features/player/queue_page.dart';
import '../features/settings/settings_page.dart';
import 'placeholder_page.dart';

/// Largura a partir da qual a navegação vai para a lateral (Windows, tablets).
const wideLayout = 840.0;

typedef _Area = ({String label, IconData icon, IconData selectedIcon, Widget page, bool wideOnly});

/// As áreas do app. No celular a barra de baixo mostra cinco; os Ajustes ficam
/// na engrenagem do topo (seis itens não cabem bem: os nomes seriam cortados).
/// Na lateral (Windows) cabem as seis.
final List<_Area> _areas = [
  (
    label: 'Biblioteca',
    icon: Icons.library_music_outlined,
    selectedIcon: Icons.library_music,
    page: const LibraryPage(),
    wideOnly: false,
  ),
  (label: 'Fila', icon: Icons.queue_music_outlined, selectedIcon: Icons.queue_music, page: const QueuePage(), wideOnly: false),
  (
    label: 'Baixar',
    icon: Icons.download_outlined,
    selectedIcon: Icons.download,
    page: const PlaceholderPage(title: 'Baixar', icon: Icons.download, coming: 'Fase 2'),
    wideOnly: false,
  ),
  (
    label: 'Reconhecer',
    icon: Icons.graphic_eq_outlined,
    selectedIcon: Icons.graphic_eq,
    page: const PlaceholderPage(title: 'Reconhecer', icon: Icons.graphic_eq, coming: 'Fase 3'),
    wideOnly: false,
  ),
  (
    label: 'Studio',
    icon: Icons.tune_outlined,
    selectedIcon: Icons.tune,
    page: const PlaceholderPage(title: 'Studio', icon: Icons.tune, coming: 'Fase 4'),
    wideOnly: false,
  ),
  (label: 'Ajustes', icon: Icons.settings_outlined, selectedIcon: Icons.settings, page: const SettingsPage(), wideOnly: true),
];

/// A moldura do app: as áreas, a navegação entre elas e o mini-player embaixo.
/// As páginas ficam vivas ao trocar de área (a lista mantém a rolagem).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  /// A área escolhida, pelo nome: assim a escolha sobrevive à troca de layout.
  var _selected = 'Biblioteca';

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideLayout;
    final visible = [for (final a in _areas) if (wide || !a.wideOnly) a];
    var index = visible.indexWhere((a) => a.label == _selected);
    if (index < 0) index = 0; // os Ajustes saem da barra quando a janela estreita
    void select(int i) => setState(() => _selected = visible[i].label);

    final pages = Column(
      children: [
        Expanded(
          child: IndexedStack(
            index: _areas.indexOf(visible[index]),
            children: [for (final a in _areas) a.page],
          ),
        ),
        const MiniPlayer(),
      ],
    );
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: index,
              onDestinationSelected: select,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final a in visible)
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
        selectedIndex: index,
        onDestinationSelected: select,
        destinations: [
          for (final a in visible) NavigationDestination(icon: Icon(a.icon), selectedIcon: Icon(a.selectedIcon), label: a.label),
        ],
      ),
    );
  }
}

/// A engrenagem dos Ajustes no topo das telas, só no layout estreito (no largo,
/// os Ajustes ficam na barra lateral).
class SettingsButton extends StatelessWidget {
  const SettingsButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= wideLayout) return const SizedBox.shrink();
    return IconButton(
      tooltip: 'Ajustes',
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsPage())),
    );
  }
}

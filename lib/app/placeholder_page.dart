// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:material_ui/material_ui.dart';

/// Tela de uma área que ainda não existe, com a fase em que ela chega.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title, required this.icon, required this.coming});

  final String title;
  final IconData icon;

  /// Quando chega, por exemplo "Fase 2".
  final String coming;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 64, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 16),
              Text('Chega na $coming.', style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      );
}

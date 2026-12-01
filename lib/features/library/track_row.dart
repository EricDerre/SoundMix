// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';

/// Altura de cada linha (fixa: a lista calcula as posições sem medir as linhas).
const trackRowHeight = 64.0;

/// Linha leve de faixa, sem ListTile: no celular o ListTile custava ~16 ms por
/// quadro só para desenhar, e esta linha, ~2,5 ms (spike S8, ADR 0006).
class TrackRow extends StatelessWidget {
  const TrackRow({super.key, required this.track, required this.onTap, this.selected = false});

  final Track track;
  final VoidCallback onTap;

  /// É a faixa que está tocando.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = Duration(milliseconds: track.durationMs ?? 0);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 40,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: selected ? scheme.primary : scheme.secondaryContainer,
                  borderRadius: const BorderRadius.all(Radius.circular(6)),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(color: selected ? scheme.primary : null),
                  ),
                  Text(
                    '${track.artist ?? 'Artista desconhecido'} · ${track.album ?? 'Álbum desconhecido'}',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (d > Duration.zero)
              Text('${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}', style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

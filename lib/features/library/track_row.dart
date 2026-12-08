// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import 'cover_image.dart';

/// Altura de cada linha (fixa: a lista calcula as posições sem medir as linhas).
const trackRowHeight = 64.0;

/// Linha leve de faixa, sem ListTile: no celular o ListTile custava ~16 ms por
/// quadro só para desenhar, e esta linha, ~2,5 ms (spike S8, ADR 0006).
class TrackRow extends StatelessWidget {
  const TrackRow({super.key, required this.track, required this.onTap, this.onLongPress, this.coverPath, this.selected = false});

  final Track track;
  final VoidCallback onTap;

  /// Segurar o dedo: o menu da faixa.
  final VoidCallback? onLongPress;

  /// Miniatura pequena da capa do álbum, se houver.
  final String? coverPath;

  /// É a faixa que está tocando.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final d = Duration(milliseconds: track.durationMs ?? 0);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            CoverBox(path: coverPath, size: 44),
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
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: selected ? scheme.primary : null,
                      fontWeight: selected ? FontWeight.w600 : null,
                    ),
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
            if (d > Duration.zero) Text(formatDuration(d), style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Linha leve genérica (artista, pasta, gênero, resultado de busca).
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.leading, required this.title, required this.subtitle, required this.onTap});

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, softWrap: false, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge),
                  Text(
                    subtitle,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ícone redondo para as linhas de artista, pasta e gênero.
class RowIcon extends StatelessWidget {
  const RowIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 44,
      child: DecoratedBox(
        decoration: BoxDecoration(color: scheme.secondaryContainer, shape: BoxShape.circle),
        child: Icon(icon, size: 22, color: scheme.onSecondaryContainer),
      ),
    );
  }
}

String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

/// "1 música", "2 músicas".
String countLabel(int n, String one, String many) => '$n ${n == 1 ? one : many}';

// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'library_providers.dart';

/// Uma capa do cache (ou um quadrado de cor, sem capa). Decodifica a imagem já
/// no tamanho da tela (cacheWidth). Com [radius] 0 não recorta nada, o que é
/// mais leve para as linhas das listas longas.
class CoverBox extends StatelessWidget {
  const CoverBox({super.key, required this.path, required this.size, this.radius = 0, this.icon = false});

  final String? path;
  final double size;
  final double radius;

  /// Mostra uma nota musical no quadrado sem capa (para capas grandes).
  final bool icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final placeholder = SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: radius == 0 ? null : BorderRadius.all(Radius.circular(radius)),
        ),
        child: icon ? Icon(Icons.music_note, size: size * 0.4, color: scheme.onSecondaryContainer) : null,
      ),
    );
    final file = path;
    if (file == null) return placeholder;
    final image = Image.file(
      File(file),
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => placeholder,
    );
    if (radius == 0) return image;
    return ClipRRect(borderRadius: BorderRadius.all(Radius.circular(radius)), clipBehavior: Clip.hardEdge, child: image);
  }
}

/// A capa de um álbum pela chave, já com o caminho certo do cache.
class AlbumArt extends ConsumerWidget {
  const AlbumArt({super.key, required this.albumKey, required this.size, this.large = false, this.radius = 8});

  final String albumKey;
  final double size;
  final bool large;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entry = ref.watch(coverFilesProvider.select((m) => m.value?[albumKey]));
    return CoverBox(path: large ? entry?.large : entry?.small, size: size, radius: radius, icon: large);
  }
}

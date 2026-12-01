// SPDX-License-Identifier: GPL-3.0-or-later
// Capas dos álbuns: acha a imagem (embutida ou na pasta) e reduz para o cache.
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:image/image.dart' as img;

/// As miniaturas de uma capa, em JPEG.
class CoverThumbs {
  const CoverThumbs(this.small, this.large);

  /// Para as linhas das listas.
  final Uint8List small;

  /// Para a grade de álbuns e a página do álbum.
  final Uint8List large;
}

/// Lados das miniaturas, em pixels.
const smallCoverSize = 128;
const largeCoverSize = 512;

/// Acha e reduz a capa de um álbum. Fica atrás de uma interface para os testes
/// e para trocar o caminho no Android, se o sistema fizer melhor.
abstract interface class CoverExtractor {
  /// Procura a capa embutida em [paths], na ordem, e depois uma imagem na
  /// pasta do álbum (só onde a plataforma deixa ler imagens). Null = sem capa.
  Future<CoverThumbs?> extract(List<String> paths, String folder);
}

/// Extrai e reduz em Dart puro (audio_metadata_reader + image), num isolate.
class DartCoverExtractor implements CoverExtractor {
  DartCoverExtractor({required this.folderImages});

  /// No Android, ler as imagens da pasta pediria outra permissão (fotos e
  /// imagens), então lá só vale a capa embutida.
  final bool folderImages;

  @override
  Future<CoverThumbs?> extract(List<String> paths, String folder) {
    final readFolder = folderImages;
    return Isolate.run(() => extractCoverSync(paths, folder, folderImages: readFolder));
  }
}

const _folderNames = ['cover', 'folder', 'front', 'albumart', 'album'];
const _imageExtensions = ['jpg', 'jpeg', 'png', 'webp'];

/// O trabalho de [DartCoverExtractor], síncrono (roda dentro do isolate).
CoverThumbs? extractCoverSync(List<String> paths, String folder, {required bool folderImages}) {
  Uint8List? bytes;
  for (final path in paths) {
    bytes = embeddedCover(path);
    if (bytes != null) break;
  }
  if (bytes == null && folderImages) bytes = folderCover(folder);
  if (bytes == null) return null;
  try {
    final image = img.decodeImage(bytes);
    if (image == null) return null;
    final large = img.copyResizeCropSquare(image, size: largeCoverSize, interpolation: img.Interpolation.average);
    final small = img.copyResize(large, width: smallCoverSize, interpolation: img.Interpolation.average);
    return CoverThumbs(img.encodeJpg(small, quality: 85), img.encodeJpg(large, quality: 85));
  } catch (_) {
    return null; // imagem corrompida ou formato que o pacote não entende
  }
}

/// A capa embutida no arquivo (a da frente, se houver várias). Nunca lança.
Uint8List? embeddedCover(String path) {
  try {
    final pictures = switch (readAllMetadata(File(path), getImage: true)) {
      final Mp3Metadata m => m.pictures,
      final VorbisMetadata m => m.pictures,
      final Mp4Metadata m => [?m.picture],
      final RiffMetadata m => m.pictures,
      final ApeMetadata m => m.pictures,
    };
    if (pictures.isEmpty) return null;
    final front = pictures.where((p) => p.pictureType == PictureType.coverFront).firstOrNull ?? pictures.first;
    return front.bytes.isEmpty ? null : front.bytes;
  } catch (_) {
    return null;
  }
}

/// Uma imagem de capa na pasta (cover.jpg, folder.png...). Nunca lança.
Uint8List? folderCover(String folder) {
  try {
    final files = Directory(folder).listSync(followLinks: false).whereType<File>();
    for (final name in _folderNames) {
      for (final f in files) {
        final base = f.uri.pathSegments.last.toLowerCase();
        final dot = base.lastIndexOf('.');
        if (dot > 0 && base.substring(0, dot) == name && _imageExtensions.contains(base.substring(dot + 1))) {
          return f.readAsBytesSync();
        }
      }
    }
  } catch (_) {
    // pasta sumiu ou sem permissão
  }
  return null;
}

// SPDX-License-Identifier: GPL-3.0-or-later
import 'models.dart';

/// Lê as tags dos arquivos de música. O leitor fica atrás desta interface
/// para poder ser trocado sem mexer no resto do app (ADR 0006).
abstract interface class TagReader {
  /// Lê as tags de [paths] e devolve na mesma ordem. Nunca lança: um arquivo
  /// que falhar volta com [TrackTags.error].
  Future<List<TrackTags>> readAll(List<String> paths);
}

// SPDX-License-Identifier: GPL-3.0-or-later
import 'models.dart';

/// De onde vêm os arquivos de música: o MediaStore no Android, as pastas
/// escolhidas no Windows (ADR 0006).
abstract interface class LibrarySource {
  /// Todos os arquivos de música que a fonte enxerga agora.
  Future<List<SourceFile>> listFiles();
}

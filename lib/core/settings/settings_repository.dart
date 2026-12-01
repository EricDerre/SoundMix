// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:convert';
import 'dart:io';

import '../db/app_database.dart';

enum ThemeChoice { system, light, dark }

/// Configurações do app, guardadas no banco (tabela `settings`).
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const _themeKey = 'theme';
  static const _foldersKey = 'library_folders';

  Stream<ThemeChoice> watchTheme() => _db.watchSetting(_themeKey).map(
        (v) => ThemeChoice.values.firstWhere((t) => t.name == v, orElse: () => ThemeChoice.system),
      );

  Future<void> setTheme(ThemeChoice choice) => _db.putSetting(_themeKey, choice.name);

  /// Pastas da biblioteca no Windows. Sem escolha, a pasta Música do usuário.
  Future<List<String>> libraryFolders() async {
    final saved = await _db.setting(_foldersKey);
    if (saved != null) return (jsonDecode(saved) as List).cast<String>();
    final home = Platform.environment['USERPROFILE'];
    return home == null ? const [] : ['$home${Platform.pathSeparator}Music'];
  }

  Future<void> setLibraryFolders(List<String> folders) => _db.putSetting(_foldersKey, jsonEncode(folders));
}

// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/app_database.dart';
import '../../core/library/library_scanner.dart';
import '../../core/platform/audio_permission.dart';
import '../../core/providers.dart';

/// Todas as faixas, em ordem de título. Reemite sozinho quando o banco muda
/// (inclusive durante a varredura, que grava em lotes).
final allTracksProvider = StreamProvider<List<Track>>((ref) => ref.watch(databaseProvider).allTracks().watch());

sealed class ScanState {
  const ScanState();
}

class ScanIdle extends ScanState {
  const ScanIdle([this.last]);

  /// O resultado da última varredura, se houve uma.
  final ScanResult? last;
}

class ScanRunning extends ScanState {
  const ScanRunning(this.done, this.total);

  final int done, total;
}

/// A pessoa não deu a permissão de ler as músicas (Android).
class ScanDenied extends ScanState {
  const ScanDenied();
}

class ScanFailed extends ScanState {
  const ScanFailed(this.message);

  final String message;
}

class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanIdle();

  /// Procura músicas novas, alteradas ou removidas. Pede a permissão se preciso.
  Future<void> scan() async {
    if (state is ScanRunning) return;
    if (!await AudioPermission.request()) {
      state = const ScanDenied();
      return;
    }
    await _run();
  }

  /// A varredura de quando o app abre: só roda se a permissão já foi dada,
  /// para não pedir nada antes de a pessoa mandar procurar.
  Future<void> scanIfAllowed() async {
    if (state is ScanRunning || !await AudioPermission.granted()) return;
    await _run();
  }

  Future<void> _run() async {
    state = const ScanRunning(0, 0);
    try {
      final result = await ref.read(libraryScannerProvider).scan(onProgress: (done, total) {
        if (ref.mounted) state = ScanRunning(done, total);
      });
      if (ref.mounted) state = ScanIdle(result);
    } catch (e) {
      if (ref.mounted) state = ScanFailed('$e');
    }
  }
}

final scanControllerProvider = NotifierProvider<ScanController, ScanState>(ScanController.new);

// SPDX-License-Identifier: GPL-3.0-or-later
// Peças de mentira para testar sem som, sem arquivos e sem o celular.
import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:soundmix/core/audio/audio_engine.dart';
import 'package:soundmix/core/audio/loudness.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/library/cover_extractor.dart';
import 'package:soundmix/core/library/library_source.dart';
import 'package:soundmix/core/library/models.dart';
import 'package:soundmix/core/library/tag_reader.dart';

AppDatabase memoryDatabase() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

class FakeSource implements LibrarySource {
  FakeSource([List<SourceFile>? files]) : files = files ?? [];

  List<SourceFile> files;

  @override
  Future<List<SourceFile>> listFiles() async => List.of(files);
}

/// Devolve as tags de [tags] pelo caminho; caminhos em [failing] "falham".
class FakeTagReader implements TagReader {
  final tags = <String, TrackTags>{};
  final failing = <String>{};
  final reads = <String>[];

  @override
  Future<List<TrackTags>> readAll(List<String> paths) async {
    reads.addAll(paths);
    return [
      for (final p in paths)
        if (failing.contains(p)) (TrackTags()..error = 'falhou') else tags[p] ?? TrackTags(),
    ];
  }
}

/// Imita a lista do mpv: os índices andam quando se insere ou tira faixas
/// antes da atual, e [finishTrack] simula o fim natural da faixa.
class FakeAudioEngine implements AudioEngine {
  final _states = StreamController<EngineState>.broadcast();
  final commands = StreamController<RemoteCommand>.broadcast();
  final playlist = <String>[];
  var index = -1;
  var playing = false;
  var completed = false;
  var loopOne = false;
  var pos = Duration.zero;

  /// Pontos de partida pedidos em cada [open].
  final starts = <Duration>[];

  void _emit() => _states.add(state);

  @override
  EngineState get state => EngineState(
        playing: playing,
        index: index,
        length: playlist.length,
        duration: const Duration(minutes: 3),
        completed: completed,
        currentUri: index >= 0 && index < playlist.length ? playlist[index] : null,
      );

  @override
  Stream<EngineState> get states => _states.stream;

  @override
  Stream<Duration> get position => const Stream.empty();

  @override
  Duration get positionNow => pos;

  @override
  Stream<Uint8List?> get coverArt => const Stream.empty();

  @override
  Stream<RemoteCommand> get remoteCommands => commands.stream;

  @override
  Future<void> open(List<EngineTrack> tracks, {int index = 0, bool play = true, Duration start = Duration.zero}) async {
    playlist
      ..clear()
      ..addAll(tracks.map((t) => t.uri));
    this.index = tracks.isEmpty ? -1 : index;
    playing = play && tracks.isNotEmpty;
    completed = false;
    pos = start;
    starts.add(start);
    _emit();
  }

  @override
  Future<void> append(EngineTrack track) async {
    playlist.add(track.uri);
    _emit();
  }

  @override
  Future<void> insert(int i, EngineTrack track) async {
    playlist.insert(i, track.uri);
    if (i <= index) index++;
    _emit();
  }

  @override
  Future<void> removeAt(int i) async {
    playlist.removeAt(i);
    if (i < index) index--;
    _emit();
  }

  @override
  Future<void> replaceAt(int i, EngineTrack track) async {
    playlist[i] = track.uri;
    _emit();
  }

  @override
  Future<void> stop() async {
    playlist.clear();
    index = -1;
    playing = false;
    _emit();
  }

  @override
  Future<void> play() async {
    playing = true;
    _emit();
  }

  @override
  Future<void> pause() async {
    playing = false;
    _emit();
  }

  @override
  Future<void> togglePlay() => playing ? pause() : play();

  @override
  Future<bool> next() async {
    if (index >= playlist.length - 1) return false;
    index++;
    pos = Duration.zero;
    _emit();
    return true;
  }

  @override
  Future<bool> previous() async {
    if (index <= 0) return false;
    index--;
    pos = Duration.zero;
    _emit();
    return true;
  }

  @override
  Future<void> seek(Duration position) async => pos = position;

  @override
  Future<void> setRepeatOne(bool on) async => loopOne = on;

  /// Os ganhos pedidos, em ordem.
  final gains = <double>[];

  @override
  Future<void> setGain(double db) async => gains.add(db);

  /// O fim natural da faixa atual: repete, passa para a próxima ou termina.
  void finishTrack() {
    pos = Duration.zero;
    if (loopOne) return;
    if (index < playlist.length - 1) {
      index++;
    } else {
      completed = true;
      playing = false;
    }
    _emit();
  }

  @override
  Future<void> dispose() => _states.close();
}

/// Devolve miniaturas de mentira para as pastas em [withCover].
class FakeCoverExtractor implements CoverExtractor {
  final withCover = <String>{};
  final calls = <String>[];

  @override
  Future<CoverThumbs?> extract(List<String> paths, String folder) async {
    calls.add(folder);
    if (!withCover.contains(folder)) return null;
    return CoverThumbs(Uint8List.fromList([1, 2, 3]), Uint8List.fromList([4, 5, 6]));
  }
}

/// Devolve as medições de [measures] pelo caminho e anota o que mediu.
class FakeLoudnessAnalyzer implements LoudnessAnalyzer {
  final measures = <String, LoudnessMeasure>{};
  final measured = <String>[];

  /// Se houver, cada medição espera por ele (para pegar uma medição no meio).
  Completer<void>? gate;

  @override
  Future<LoudnessMeasure?> measure(String path) async {
    measured.add(path);
    await gate?.future;
    return measures[path];
  }

  @override
  Future<void> dispose() async {}
}

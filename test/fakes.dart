// SPDX-License-Identifier: GPL-3.0-or-later
// Peças de mentira para testar sem som, sem arquivos e sem o celular.
import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:soundmix/core/audio/audio_engine.dart';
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

class FakeAudioEngine implements AudioEngine {
  final _states = StreamController<EngineState>.broadcast();
  final opened = <List<EngineTrack>>[];
  var _state = const EngineState();

  void _set(EngineState s) {
    _state = s;
    _states.add(s);
  }

  @override
  EngineState get state => _state;

  @override
  Stream<EngineState> get states => _states.stream;

  @override
  Stream<Duration> get position => const Stream.empty();

  @override
  Future<void> openQueue(List<EngineTrack> tracks, {int start = 0, bool play = true}) async {
    opened.add(tracks);
    _set(_state.copyWith(index: start, length: tracks.length, playing: play, duration: const Duration(minutes: 3)));
  }

  @override
  Future<void> play() async => _set(_state.copyWith(playing: true));

  @override
  Future<void> pause() async => _set(_state.copyWith(playing: false));

  @override
  Future<void> togglePlay() => _state.playing ? pause() : play();

  @override
  Future<void> next() async => _set(_state.copyWith(index: _state.index + 1));

  @override
  Future<void> previous() async => _set(_state.copyWith(index: _state.index - 1));

  @override
  Future<void> jump(int index) async => _set(_state.copyWith(index: index));

  @override
  Future<void> seek(Duration position) async {}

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

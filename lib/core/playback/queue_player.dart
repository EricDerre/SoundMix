// SPDX-License-Identifier: GPL-3.0-or-later
// A fila de reprodução, estilo Musicolet: a fila inteira fica no app (e no
// banco, para retomar de onde parou), e o motor recebe só uma janela dela —
// anterior, atual e próxima —, o bastante para o gapless e para os botões do
// sistema. Até 20 filas guardadas, cada uma com a faixa e o ponto em que parou.
import 'dart:async';
import 'dart:math';

import '../audio/audio_engine.dart';
import '../db/app_database.dart';

enum QueueRepeat { off, all, one }

class QueueState {
  const QueueState({
    this.queueId,
    this.name = '',
    this.items = const [],
    this.index = 0,
    this.repeat = QueueRepeat.off,
    this.ended = false,
  });

  /// A fila no banco (null = nenhuma fila).
  final int? queueId;

  /// De onde a fila veio ("Todas as músicas", o nome do álbum...).
  final String name;
  final List<Track> items;
  final int index;
  final QueueRepeat repeat;

  /// A fila tocou até o fim (sem repetir).
  final bool ended;

  Track? get current => index >= 0 && index < items.length ? items[index] : null;

  QueueState copyWith({int? Function()? queueId, String? name, List<Track>? items, int? index, QueueRepeat? repeat, bool? ended}) =>
      QueueState(
        queueId: queueId == null ? this.queueId : queueId(),
        name: name ?? this.name,
        items: items ?? this.items,
        index: index ?? this.index,
        repeat: repeat ?? this.repeat,
        ended: ended ?? this.ended,
      );
}

/// O que o motor tem agora: anterior, atual e próxima (como uri).
class _Window {
  const _Window(this.prev, this.current, this.next);

  final String? prev;
  final String current;
  final String? next;

  /// Onde a faixa atual está na lista do motor.
  int get currentSlot => prev == null ? 0 : 1;
}

class QueuePlayer {
  QueuePlayer({required this.engine, required this.db, int Function()? nowMs, Random? random})
      : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch),
        _random = random ?? Random();

  final AudioEngine engine;
  final AppDatabase db;
  final int Function() _nowMs;
  final Random _random;

  static const _activeKey = 'active_queue';
  static const _repeatKey = 'repeat';

  /// De quanto em quanto tempo o ponto da música é salvo enquanto toca.
  static const saveEvery = Duration(seconds: 15);

  final _states = StreamController<QueueState>.broadcast();
  QueueState _state = const QueueState();
  _Window? _window;
  Future<void> _tail = Future.value();
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _saveTimer;
  bool _wasPlaying = false;

  QueueState get state => _state;
  Stream<QueueState> get states => _states.stream;

  void _set(QueueState next) {
    _state = next;
    _states.add(next);
  }

  /// Uma operação de cada vez: os pedidos da tela e os avisos do motor podem
  /// chegar juntos, e a janela no motor só fica certa se forem em ordem.
  Future<T> _serial<T>(Future<T> Function() op) {
    final result = _tail.then((_) => op());
    _tail = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// Liga ao motor e retoma a última fila, pausada no ponto em que parou.
  Future<void> init() async {
    final repeat = await db.setting(_repeatKey);
    _set(_state.copyWith(repeat: QueueRepeat.values.firstWhere((r) => r.name == repeat, orElse: () => QueueRepeat.off)));
    _subs
      ..add(engine.states.listen((s) => _serial(() => _onEngine(s))))
      ..add(engine.remoteCommands.listen((c) => c == RemoteCommand.next ? next() : previous()));
    final active = int.tryParse(await db.setting(_activeKey) ?? '');
    if (active != null) await _serial(() => _openQueue(active, play: false));
  }

  // ---------------------------------------------------------------- janela

  int? _neighbor(int i, int delta) {
    final n = _state.items.length;
    final j = i + delta;
    if (j >= 0 && j < n) return j;
    if (_state.repeat == QueueRepeat.all && n > 1) return (j + n) % n;
    return null;
  }

  EngineTrack _track(int i) {
    final t = _state.items[i];
    return EngineTrack(path: t.path, title: t.title, artist: t.artist, album: t.album);
  }

  String? _uri(int? i) => i == null ? null : _track(i).uri;

  bool get _loopOne =>
      _state.repeat == QueueRepeat.one || (_state.repeat == QueueRepeat.all && _state.items.length == 1);

  /// Abre a janela em volta de [i] no motor.
  Future<void> _load(int i, {required bool play, Duration start = Duration.zero}) async {
    final prev = _neighbor(i, -1), next = _neighbor(i, 1);
    _window = _Window(_uri(prev), _uri(i)!, _uri(next));
    _set(_state.copyWith(index: i, ended: false));
    await engine.setRepeatOne(_loopOne);
    await engine.open(
      [if (prev != null) _track(prev), _track(i), if (next != null) _track(next)],
      index: prev == null ? 0 : 1,
      play: play,
      start: start,
    );
  }

  /// Anda uma faixa na janela. Com [engineMoved], o motor já foi (o fim natural
  /// de uma música); senão, este método pede ao motor.
  Future<void> _step({required bool forward, required bool engineMoved}) async {
    final w = _window;
    if (w == null) return;
    final target = forward ? _neighbor(_state.index, 1) : _neighbor(_state.index, -1);
    if (target == null) return;
    final newPrev = _neighbor(target, -1), newNext = _neighbor(target, 1);
    _window = _Window(_uri(newPrev), _uri(target)!, _uri(newNext));
    _set(_state.copyWith(index: target, ended: false));
    if (!engineMoved) forward ? await engine.next() : await engine.previous();
    if (forward) {
      // Motor: [anterior?, atual, próxima] → [atual, próxima, nova próxima].
      if (w.prev != null) await engine.removeAt(0);
      if (newNext != null) await engine.append(_track(newNext));
    } else {
      // Motor: [anterior, atual, próxima?] → [nova anterior, anterior, atual].
      if (w.next != null) await engine.removeAt(w.currentSlot + 1);
      if (newPrev != null) await engine.insert(0, _track(newPrev));
    }
    await _savePositionNow(Duration.zero);
  }

  /// Depois de uma mudança na fila, acerta a anterior e a próxima no motor
  /// sem interromper a faixa atual.
  Future<void> _syncNeighbors() async {
    final w = _window;
    if (w == null || _state.current == null) return;
    final prev = _uri(_neighbor(_state.index, -1));
    final next = _uri(_neighbor(_state.index, 1));
    var slot = w.currentSlot;
    if (prev != w.prev) {
      if (w.prev != null && prev != null) {
        await engine.replaceAt(0, _track(_neighbor(_state.index, -1)!));
      } else if (w.prev != null) {
        await engine.removeAt(0);
        slot = 0;
      } else {
        await engine.insert(0, _track(_neighbor(_state.index, -1)!));
        slot = 1;
      }
    }
    if (next != w.next) {
      if (w.next != null && next != null) {
        await engine.replaceAt(slot + 1, _track(_neighbor(_state.index, 1)!));
      } else if (w.next != null) {
        await engine.removeAt(slot + 1);
      } else {
        await engine.append(_track(_neighbor(_state.index, 1)!));
      }
    }
    _window = _Window(prev, w.current, next);
    await engine.setRepeatOne(_loopOne);
  }

  /// O que o motor avisou: fim natural de uma faixa, fim da fila, pausa.
  Future<void> _onEngine(EngineState s) async {
    // Confere a faixa e a posição dela na lista do motor: assim um aviso
    // atrasado, ou a mesma faixa duas vezes na janela, não confunde a fila.
    final w = _window;
    if (w != null && s.currentUri != null) {
      if (s.currentUri == w.next && s.index == w.currentSlot + 1) {
        await _step(forward: true, engineMoved: true);
      } else if (s.currentUri == w.prev && s.index == w.currentSlot - 1) {
        await _step(forward: false, engineMoved: true);
      }
    }
    if (s.completed && !s.playing && _window?.next == null && _state.current != null && !_state.ended) {
      _set(_state.copyWith(ended: true));
    }
    if (s.playing != _wasPlaying) {
      // O timer que salva o ponto só roda tocando: pausado, o app fica quieto
      // (o HyperOS encerra quem gasta CPU em segundo plano com a tela apagada).
      _saveTimer?.cancel();
      _saveTimer = s.playing ? Timer.periodic(saveEvery, (_) => savePosition()) : null;
      if (!s.playing) await savePosition();
    }
    _wasPlaying = s.playing;
  }

  // ---------------------------------------------------------------- controles

  Future<void> togglePlay() => _serial(() async {
        if (_state.current == null) return;
        if (_state.ended) return _load(0, play: true);
        await engine.togglePlay();
      });

  Future<void> next() => _serial(() => _step(forward: true, engineMoved: false));

  /// Com mais de 3 s tocados, volta ao começo da faixa (como no Musicolet);
  /// senão, vai para a anterior.
  Future<void> previous() => _serial(() async {
        if (engine.positionNow > const Duration(seconds: 3) || _neighbor(_state.index, -1) == null) {
          await engine.seek(Duration.zero);
          return;
        }
        await _step(forward: false, engineMoved: false);
      });

  Future<void> jump(int index) => _serial(() async {
        if (index < 0 || index >= _state.items.length) return;
        await _load(index, play: true);
        await _savePositionNow(Duration.zero);
      });

  Future<void> seek(Duration position) => engine.seek(position);

  Future<void> setRepeat(QueueRepeat mode) => _serial(() async {
        _set(_state.copyWith(repeat: mode));
        await db.putSetting(_repeatKey, mode.name);
        await _syncNeighbors();
      });

  // ---------------------------------------------------------------- filas

  /// Toca [tracks] a partir de [start] numa fila nova (a anterior fica guardada).
  /// Com [shuffle], embaralha a lista e começa pela primeira.
  Future<void> playList(List<Track> tracks, {int start = 0, String name = '', bool shuffle = false}) =>
      _serial(() async {
        if (tracks.isEmpty) return;
        await savePosition();
        var items = List<Track>.of(tracks);
        if (shuffle) {
          items.shuffle(_random);
          start = 0;
        }
        final id = await db.createQueue(name, [for (final t in items) t.id], nowMs: _nowMs(), position: start);
        await db.putSetting(_activeKey, '$id');
        _set(_state.copyWith(queueId: () => id, name: name, items: items, index: start));
        await _load(start, play: true);
      });

  /// Troca para outra fila guardada, no ponto em que ela parou.
  Future<void> switchQueue(int queueId) => _serial(() async {
        if (queueId == _state.queueId) return;
        final wasPlaying = engine.state.playing;
        await _savePositionNow(engine.positionNow);
        await _openQueue(queueId, play: wasPlaying);
      });

  Future<void> deleteQueue(int queueId) => _serial(() async {
        await db.deleteQueue(queueId);
        if (queueId != _state.queueId) return;
        final rest = await db.queueList().get();
        if (rest.isEmpty) {
          await engine.stop();
          _window = null;
          _set(_state.copyWith(queueId: () => null, name: '', items: const [], index: 0, ended: false));
        } else {
          await _openQueue(rest.first.id, play: false);
        }
      });

  Future<void> _openQueue(int queueId, {required bool play}) async {
    final queue = await db.queueById(queueId);
    final items = queue == null ? const <Track>[] : await db.queueTracks(queueId).get();
    if (queue == null || items.isEmpty) return;
    await db.putSetting(_activeKey, '$queueId');
    final index = queue.position.clamp(0, items.length - 1);
    _set(_state.copyWith(queueId: () => queueId, name: queue.name, items: items, index: index));
    await _load(index, play: play, start: Duration(milliseconds: queue.positionMs));
  }

  // ---------------------------------------------------------------- edição

  /// Coloca [track] logo depois da atual.
  Future<void> playNext(Track track) => _edit((items) => items.insert(_state.current == null ? 0 : _state.index + 1, track));

  /// Coloca [track] no fim da fila.
  Future<void> enqueue(Track track) => _edit((items) => items.add(track));

  /// Tira a faixa [i] da fila. Tirar a atual passa para a seguinte.
  Future<void> removeAt(int i) => _serial(() async {
        if (i < 0 || i >= _state.items.length) return;
        final items = List<Track>.of(_state.items)..removeAt(i);
        if (items.isEmpty) {
          await _commit(items, 0);
          await engine.stop();
          _window = null;
          return;
        }
        if (i == _state.index) {
          final playing = engine.state.playing;
          await _commit(items, min(i, items.length - 1));
          await _load(_state.index, play: playing);
          return;
        }
        await _commit(items, i < _state.index ? _state.index - 1 : _state.index);
        await _syncNeighbors();
      });

  /// Move a faixa de [from] para [to] (índices da lista já sem ela, como no
  /// ReorderableListView depois do ajuste).
  Future<void> move(int from, int to) => _serial(() async {
        final items = List<Track>.of(_state.items);
        if (from < 0 || from >= items.length) return;
        final current = _state.current;
        final moved = items.removeAt(from);
        items.insert(to.clamp(0, items.length), moved);
        await _commit(items, current == null ? 0 : _indexOf(items, current, from == _state.index ? to : null));
        await _syncNeighbors();
      });

  /// Embaralha a fila: a atual vai para o começo e as outras vêm em ordem aleatória.
  Future<void> shuffle() => _serial(() async {
        final current = _state.current;
        if (current == null) return;
        final rest = List<Track>.of(_state.items)..removeAt(_state.index);
        rest.shuffle(_random);
        await _commit([current, ...rest], 0);
        await _syncNeighbors();
      });

  int _indexOf(List<Track> items, Track current, int? movedTo) {
    if (movedTo != null) return movedTo.clamp(0, items.length - 1);
    final i = items.indexWhere((t) => identical(t, current));
    return i < 0 ? 0 : i;
  }

  Future<void> _edit(void Function(List<Track> items) change) => _serial(() async {
        final items = List<Track>.of(_state.items);
        change(items);
        if (_state.queueId == null) {
          // Sem fila ainda: cria uma com o que foi pedido.
          final id = await db.createQueue('', [for (final t in items) t.id], nowMs: _nowMs());
          await db.putSetting(_activeKey, '$id');
          _set(_state.copyWith(queueId: () => id, items: items, index: 0));
          await _load(0, play: true);
          return;
        }
        final current = _state.current;
        await _commit(items, current == null ? 0 : _indexOf(items, current, null));
        await _syncNeighbors();
      });

  Future<void> _commit(List<Track> items, int index) async {
    _set(_state.copyWith(items: items, index: index));
    final id = _state.queueId;
    if (id == null) return;
    await db.setQueueItems(id, [for (final t in items) t.id]);
    await db.saveQueuePosition(id, position: index, positionMs: engine.positionNow.inMilliseconds, nowMs: _nowMs());
  }

  // ---------------------------------------------------------------- ponto

  /// Guarda a faixa atual e o ponto dela (pausa, troca de faixa, a cada 15 s
  /// tocando e quando o app sai da tela).
  Future<void> savePosition() => _savePositionNow(engine.positionNow);

  Future<void> _savePositionNow(Duration position) async {
    final id = _state.queueId;
    if (id == null || _state.current == null) return;
    await db.saveQueuePosition(id, position: _state.index, positionMs: position.inMilliseconds, nowMs: _nowMs());
  }

  /// Espera as operações pendentes e as que elas dispararem (para os testes).
  Future<void> settled() async {
    Future<void> tail;
    do {
      tail = _tail;
      await tail;
      await Future<void>.delayed(Duration.zero);
    } while (!identical(tail, _tail));
  }

  Future<void> dispose() async {
    _saveTimer?.cancel();
    for (final s in _subs) {
      await s.cancel();
    }
    await _states.close();
  }
}

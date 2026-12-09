// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:math';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soundmix/core/audio/audio_engine.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/playback/queue_player.dart';
import 'package:soundmix/core/text/sort_key.dart';

import 'fakes.dart';

void main() {
  late AppDatabase db;
  late FakeAudioEngine engine;
  late QueuePlayer qp;
  late List<Track> tracks;

  String uri(int i) => EngineTrack.uriOf(tracks[i].path);
  List<String> uris(List<int> ids) => [for (final i in ids) uri(i)];

  Future<QueuePlayer> newPlayer(FakeAudioEngine e) async {
    final p = QueuePlayer(engine: e, db: db, nowMs: () => 1000, random: Random(7));
    await p.init();
    return p;
  }

  setUp(() async {
    db = memoryDatabase();
    await db.upsertTracks([
      for (var i = 0; i < 6; i++)
        TracksCompanion.insert(
          path: '/m/$i.opus',
          folder: '/m',
          size: 1,
          modifiedMs: 1,
          addedMs: 1,
          format: 'opus',
          title: 'Faixa $i',
          sortTitle: sortKey('Faixa $i'),
          sortArtist: '',
          sortAlbum: '',
        ),
    ]);
    tracks = await db.allTracks().get();
    engine = FakeAudioEngine();
    qp = await newPlayer(engine);
  });

  tearDown(() async {
    await qp.dispose();
    await db.close();
  });

  test('tocar uma lista abre a janela anterior/atual/próxima no motor', () async {
    await qp.playList(tracks, start: 2, name: 'Todas');
    await qp.settled();
    expect(qp.state.index, 2);
    expect(engine.playlist, uris([1, 2, 3]));
    expect(engine.index, 1);
    expect(engine.playing, isTrue);
    final queues = await db.queueList().get();
    expect((queues.single.name, queues.single.size), ('Todas', 6));
  });

  test('no começo da fila não há anterior na janela', () async {
    await qp.playList(tracks);
    await qp.settled();
    expect(engine.playlist, uris([0, 1]));
    expect(engine.index, 0);
  });

  test('o fim natural de uma faixa anda a fila e a janela (gapless)', () async {
    await qp.playList(tracks, start: 2);
    await qp.settled();
    engine.finishTrack();
    await qp.settled();
    expect(qp.state.index, 3);
    expect(engine.playlist, uris([2, 3, 4]));
    expect(engine.index, 1);
  });

  test('próxima e anterior pelos botões', () async {
    await qp.playList(tracks, start: 1);
    await qp.settled();
    await qp.next();
    await qp.settled();
    expect((qp.state.index, engine.index), (2, 1));
    expect(engine.playlist, uris([1, 2, 3]));
    await qp.previous();
    await qp.settled();
    expect((qp.state.index, engine.index), (1, 1));
    expect(engine.playlist, uris([0, 1, 2]));
  });

  test('anterior com mais de 3 s tocados volta ao começo da faixa', () async {
    await qp.playList(tracks, start: 3);
    await qp.settled();
    engine.pos = const Duration(seconds: 40);
    await qp.previous();
    await qp.settled();
    expect(qp.state.index, 3);
    expect(engine.pos, Duration.zero);
  });

  test('sem repetir, a fila para no fim; tocar de novo recomeça do início', () async {
    await qp.playList(tracks, start: 5);
    await qp.settled();
    expect(engine.playlist, uris([4, 5]));
    await qp.next();
    await qp.settled();
    expect(qp.state.index, 5, reason: 'não há próxima');
    engine.finishTrack();
    await qp.settled();
    expect(qp.state.ended, isTrue);
    await qp.togglePlay();
    await qp.settled();
    expect((qp.state.index, qp.state.ended, engine.playing), (0, false, true));
  });

  test('repetir tudo: depois da última vem a primeira', () async {
    await qp.setRepeat(QueueRepeat.all);
    await qp.playList(tracks, start: 5);
    await qp.settled();
    expect(engine.playlist, uris([4, 5, 0]));
    engine.finishTrack();
    await qp.settled();
    expect(qp.state.index, 0);
    expect(engine.playlist, uris([5, 0, 1]));
  });

  test('repetir uma: o motor repete a faixa', () async {
    await qp.playList(tracks, start: 1);
    await qp.setRepeat(QueueRepeat.one);
    await qp.settled();
    expect(engine.loopOne, isTrue);
    engine.finishTrack();
    await qp.settled();
    expect(qp.state.index, 1);
  });

  test('tocar a seguir e pôr no fim acertam a próxima no motor', () async {
    await qp.playList(tracks.sublist(0, 3), start: 0);
    await qp.settled();
    await qp.playNext(tracks[5]);
    await qp.settled();
    expect(qp.state.items.map((t) => t.id), [tracks[0].id, tracks[5].id, tracks[1].id, tracks[2].id]);
    expect(engine.playlist, uris([0, 5]));
    await qp.enqueue(tracks[4]);
    await qp.settled();
    expect(qp.state.items.last.id, tracks[4].id);
    expect((await db.queueTracks(qp.state.queueId!).get()).length, 5, reason: 'a fila fica salva');
  });

  test('tirar a faixa atual passa para a seguinte; tirar a próxima acerta a janela', () async {
    await qp.playList(tracks, start: 2);
    await qp.settled();
    await qp.removeAt(3);
    await qp.settled();
    expect(engine.playlist, uris([1, 2, 4]));
    await qp.removeAt(2);
    await qp.settled();
    expect(qp.state.current!.id, tracks[4].id);
    expect(engine.playlist, uris([1, 4, 5]));
  });

  test('mover faixas mantém a atual e acerta a janela', () async {
    await qp.playList(tracks, start: 1);
    await qp.settled();
    await qp.move(5, 2); // a última vai para logo depois da atual
    await qp.settled();
    expect(qp.state.index, 1);
    expect(engine.playlist, uris([0, 1, 5]));
    await qp.move(1, 4); // a atual vai para a posição 4
    await qp.settled();
    expect(qp.state.index, 4);
    expect(qp.state.current!.id, tracks[1].id);
  });

  test('embaralhar põe a atual no começo e mantém as mesmas faixas', () async {
    await qp.playList(tracks, start: 3);
    await qp.settled();
    await qp.shuffle();
    await qp.settled();
    expect(qp.state.index, 0);
    expect(qp.state.current!.id, tracks[3].id);
    expect(qp.state.items.map((t) => t.id).toSet(), tracks.map((t) => t.id).toSet());
    expect(engine.playlist.first, uri(3));
  });

  test('retoma a última fila na faixa e no ponto em que parou, pausada', () async {
    await qp.playList(tracks, start: 2);
    await qp.settled();
    engine.finishTrack();
    await qp.settled();
    engine.pos = const Duration(seconds: 42);
    await qp.togglePlay(); // pausa → salva o ponto
    await qp.settled();

    final engine2 = FakeAudioEngine();
    final qp2 = await newPlayer(engine2);
    await qp2.settled();
    expect(qp2.state.index, 3);
    expect(qp2.state.items.length, 6);
    expect(engine2.playing, isFalse);
    expect(engine2.starts.last, const Duration(seconds: 42));
    expect(engine2.playlist, uris([2, 3, 4]));
    await qp2.dispose();
  });

  test('cada lista tocada vira uma fila nova; trocar de fila volta ao ponto dela', () async {
    await qp.playList(tracks, start: 4, name: 'A');
    await qp.settled();
    final first = qp.state.queueId!;
    await qp.playList(tracks.sublist(0, 2), name: 'B');
    await qp.settled();
    await qp.switchQueue(first);
    await qp.settled();
    expect((qp.state.name, qp.state.index), ('A', 4));
  });

  test('guarda no máximo 20 filas', () async {
    for (var i = 0; i < AppDatabase.maxQueues + 2; i++) {
      await db.createQueue('Q$i', [tracks.first.id], nowMs: i);
    }
    expect((await db.queueList().get()).length, AppDatabase.maxQueues);
  });

  test('próxima e anterior vindas do sistema (notificação, fone) andam a fila', () async {
    await qp.playList(tracks, start: 1);
    await qp.settled();
    engine.commands.add(RemoteCommand.next);
    await Future<void>.delayed(Duration.zero);
    await qp.settled();
    expect(qp.state.index, 2);
  });

  test('a faixa apagada da biblioteca some da fila salva', () async {
    await qp.playList(tracks, start: 0);
    await qp.settled();
    await db.deleteTracks([tracks[5].id]);
    expect((await db.queueTracks(qp.state.queueId!).get()).length, 5);
  });

  test('pausado, a fila não deixa timer rodando (o app fica quieto)', () {
    fakeAsync((fake) {
      final e = FakeAudioEngine();
      final p = QueuePlayer(engine: e, db: db, nowMs: () => 1000);
      p.init();
      fake.elapse(const Duration(milliseconds: 50));
      p.playList(tracks);
      fake.elapse(const Duration(milliseconds: 50));
      expect(e.playing, isTrue);
      expect(fake.periodicTimerCount, 1, reason: 'tocando: o timer que salva o ponto');
      p.togglePlay();
      fake.elapse(const Duration(milliseconds: 50));
      expect(e.playing, isFalse);
      expect(fake.periodicTimerCount, 0, reason: 'pausado: nenhum timer');
      p.dispose();
      fake.flushMicrotasks();
    });
  });
}

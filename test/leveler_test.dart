// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:async';

import 'dart:ui' show AppLifecycleState;

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:soundmix/core/audio/loudness.dart';
import 'package:soundmix/core/db/app_database.dart';
import 'package:soundmix/core/playback/leveler.dart';
import 'package:soundmix/core/playback/queue_player.dart';
import 'package:soundmix/core/text/sort_key.dart';

import 'fakes.dart';

void main() {
  group('conta do ganho', () {
    test('leva a música ao alvo (-18 LUFS)', () {
      expect(levelingGain(loudness: -9, truePeak: -12), -9); // alta: abaixa 9 dB
      expect(levelingGain(loudness: -22, truePeak: -10), 4); // baixa: sobe 4 dB
    });

    test('o pico não passa de -1 dBTP depois do ganho', () {
      // Pediria +6 dB, mas o pico em -3 dBTP só deixa subir 2 dB.
      expect(levelingGain(loudness: -24, truePeak: -3), 2);
      // Pico acima do teto: abaixa mesmo estando abaixo do alvo.
      expect(levelingGain(loudness: -20, truePeak: 0.5), closeTo(-1.5, 1e-9));
    });

    test('fica entre -12 e +12 dB', () {
      expect(levelingGain(loudness: -40, truePeak: -30), 12);
      expect(levelingGain(loudness: 0, truePeak: -1), -12);
    });

    test('pico linear em dB', () {
      expect(peakDb(1), 0);
      expect(peakDb(0.5), closeTo(-6.02, 0.01));
      expect(peakDb(1.122), closeTo(1.0, 0.01)); // pico real acima do fundo de escala
      expect(peakDb(null), 0, reason: 'sem pico: o pior caso');
      expect(peakDb(0), 0);
    });

    test('lê o resultado do filtro ebur128 (JSON do mpv)', () {
      // Como o mpv entregou no Windows para fade.flac (08/12/2026).
      const raw = '{"lavfi.r128.M":"-76.924","lavfi.r128.S":"-51.318","lavfi.r128.I":"-6.921",'
          '"lavfi.r128.LRA":"4.780","lavfi.r128.true_peaks_ch0":"1.112","lavfi.r128.true_peaks_ch1":"1.120",'
          '"lavfi.r128.true_peak":"1.120"}';
      final m = parseEbur128(raw)!;
      expect(m.integrated, closeTo(-6.921, 1e-9));
      expect(m.truePeak, closeTo(0.98, 0.01)); // 1,120 linear
      // Sem o pico geral: o maior dos canais.
      final ch = parseEbur128('{"lavfi.r128.I":"-20","lavfi.r128.true_peaks_ch0":"0.5","lavfi.r128.true_peaks_ch1":"0.25"}')!;
      expect(ch.truePeak, closeTo(-6.02, 0.01));
      // Sem pico nenhum: o pior caso (0 dB).
      expect(parseEbur128('{"lavfi.r128.I":"-20"}')!.truePeak, 0);
      // Silêncio (-70), sem a loudness, vazio ou quebrado: sem medição.
      expect(parseEbur128('{"lavfi.r128.I":"-70.0","lavfi.r128.true_peak":"0.0"}'), isNull);
      expect(parseEbur128('{"lavfi.r128.M":"-20"}'), isNull);
      expect(parseEbur128(''), isNull);
      expect(parseEbur128(null), isNull);
      expect(parseEbur128('{quebrado'), isNull);
    });

    test('a loudness do álbum é a média da energia, pesada pela duração', () {
      expect(albumLoudness([(loudness: -10, durationMs: 1000), (loudness: -10, durationMs: 3000)]), closeTo(-10, 1e-9));
      // Duas faixas iguais em duração: -10 e -20 LUFS dão ~-12,6 (a mais alta pesa mais).
      expect(
        albumLoudness([(loudness: -10, durationMs: 1000), (loudness: -20, durationMs: 1000)]),
        closeTo(-12.6, 0.05),
      );
    });
  });

  group('Leveler', () {
    late AppDatabase db;
    late FakeAudioEngine engine;
    late FakeLoudnessAnalyzer analyzer;
    late QueuePlayer queue;
    late Leveler leveler;
    late List<Track> tracks;
    var visible = false;

    Future<void> settle() async {
      await queue.settled();
      for (var i = 0; i < 5; i++) {
        await leveler.pump();
        await Future<void>.delayed(Duration.zero);
      }
    }

    setUp(() async {
      db = memoryDatabase();
      // Faixas 0–2 no álbum A, 3–5 no álbum B.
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
            album: Value(i < 3 ? 'A' : 'B'),
            durationMs: const Value(1000),
            sortTitle: sortKey('Faixa $i'),
            sortArtist: '',
            sortAlbum: sortKey(i < 3 ? 'A' : 'B'),
            albumKey: Value(albumKey(album: i < 3 ? 'A' : 'B', folder: '/m')),
          ),
      ]);
      tracks = await (db.select(db.tracks)..orderBy([(t) => OrderingTerm(expression: t.id)])).get();
      engine = FakeAudioEngine();
      analyzer = FakeLoudnessAnalyzer();
      for (var i = 0; i < 6; i++) {
        // Volumes diferentes: -10, -14, -18, -22... LUFS, picos baixos.
        analyzer.measures['/m/$i.opus'] = LoudnessMeasure(integrated: -10.0 - 4 * i, truePeak: -20);
      }
      queue = QueuePlayer(engine: engine, db: db, nowMs: () => 1);
      await queue.init();
      visible = false;
      leveler = Leveler(engine: engine, db: db, analyzer: analyzer, queue: queue, libraryAllowed: () => visible);
      await leveler.init();
    });

    tearDown(() async {
      await leveler.dispose();
      await queue.dispose();
      await db.close();
    });

    test('por faixa: mede a atual e as próximas, e aplica o ganho de cada uma', () async {
      await queue.playList(tracks, start: 0);
      await settle();
      // Faixa 0 (-10 LUFS) → -8 dB.
      expect(engine.gains.last, -8);
      // Com a tela apagada, só a atual e as próximas da fila (4) são medidas.
      expect(analyzer.measured.toSet(), {'/m/0.opus', '/m/1.opus', '/m/2.opus', '/m/3.opus'});
      await queue.next();
      await settle();
      expect(engine.gains.last, -4); // faixa 1 (-14 LUFS)
    });

    test('a biblioteca inteira só é medida com o app na tela', () async {
      visible = true;
      await queue.playList(tracks.sublist(0, 1), start: 0);
      await settle();
      expect(analyzer.measured.length, 6);
      expect(await db.countToMeasure().getSingle(), 0);
    });

    test('por álbum: o mesmo ganho em todas as faixas do álbum', () async {
      visible = true;
      await leveler.setMode(LevelingMode.album);
      await queue.playList(tracks, start: 0);
      await settle();
      final albumGain = await leveler.gainFor(tracks[0]);
      expect(await leveler.gainFor(tracks[1]), albumGain);
      expect(await leveler.gainFor(tracks[2]), albumGain);
      expect(await leveler.gainFor(tracks[3]), isNot(albumGain), reason: 'outro álbum');
    });

    test('desligado: ganho 0', () async {
      await queue.playList(tracks, start: 1);
      await settle();
      expect(engine.gains.last, -4);
      await leveler.setMode(LevelingMode.off);
      expect(engine.gains.last, 0);
    });

    test('outro jeito de medir: as medições antigas são refeitas', () async {
      await db.saveLoudness(tracks[0].id, loudness: -9, truePeak: -1);
      await db.saveLoudness(tracks[1].id); // "não deu para medir"
      await db.putSetting('loudness_method', 'nativo');
      final again = Leveler(engine: engine, db: db, analyzer: analyzer, queue: queue, libraryAllowed: () => false);
      await again.init();
      expect(await db.countToMeasure().getSingle(), 6);
      expect(await db.setting('loudness_method'), Leveler.method);
      // Com o mesmo jeito, nada é apagado.
      await db.saveLoudness(tracks[0].id, loudness: -9, truePeak: -1);
      final same = Leveler(engine: engine, db: db, analyzer: analyzer, queue: queue, libraryAllowed: () => false);
      await same.init();
      expect(await db.countToMeasure().getSingle(), 5);
      await again.dispose();
      await same.dispose();
    });

    test('o medidor melhorou: só as faixas que falharam são medidas de novo', () async {
      await db.saveLoudness(tracks[0].id, loudness: -9, truePeak: -1);
      await db.saveLoudness(tracks[1].id); // "não deu para medir"
      await db.putSetting('loudness_revision', '1');
      final again = Leveler(engine: engine, db: db, analyzer: analyzer, queue: queue, libraryAllowed: () => false);
      await again.init();
      expect((await db.trackLoudness(tracks[0].id).getSingle()).loudnessState, 1);
      expect((await db.trackLoudness(tracks[1].id).getSingle()).loudnessState, 0);
      expect(await db.setting('loudness_revision'), '${Leveler.revision}');
      await again.dispose();
    });

    test('na tela: com o foco ou visível sem ele', () {
      expect(isOnScreen(AppLifecycleState.resumed), isTrue);
      expect(isOnScreen(AppLifecycleState.inactive), isTrue, reason: 'cortina, diálogo do sistema, tela dividida');
      expect(isOnScreen(AppLifecycleState.hidden), isFalse);
      expect(isOnScreen(AppLifecycleState.paused), isFalse);
      expect(isOnScreen(AppLifecycleState.detached), isFalse);
      expect(isOnScreen(null), isFalse);
    });

    test('volta à tela no meio de uma medição: segue medindo a biblioteca', () async {
      final gate = Completer<void>();
      analyzer.gate = gate;
      await queue.playList(tracks.sublist(0, 1), start: 0); // começa a medir a faixa 0
      await queue.settled();
      await Future<void>.delayed(Duration.zero);
      expect(analyzer.measured, ['/m/0.opus']);
      // O app volta à tela no meio da medição: o pedido fica guardado.
      visible = true;
      await leveler.pump();
      gate.complete();
      for (var i = 0; i < 50 && await db.countToMeasure().getSingle() > 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      expect(analyzer.measured.length, 6);
    });

    test('arquivo que não dá para medir não é medido de novo', () async {
      analyzer.measures.remove('/m/0.opus');
      await queue.playList(tracks.sublist(0, 1), start: 0);
      await settle();
      expect(await leveler.gainFor(tracks[0]), 0, reason: 'nada medido ainda');
      expect(analyzer.measured.where((p) => p == '/m/0.opus').length, 1);
    });

    test('sem medição: o ganho da faixa típica da biblioteca, sem subir o volume', () async {
      expect(await leveler.gainFor(tracks[0]), 0, reason: 'nada medido');
      // Medidas -10, -14 e -18 LUFS: a típica é -14, e o ganho -4 dB.
      for (var i = 1; i <= 3; i++) {
        await db.saveLoudness(tracks[i].id, loudness: -6.0 - 4 * i, truePeak: -20);
      }
      expect(await leveler.gainFor(tracks[0]), -4);
      await db.saveLoudness(tracks[0].id); // não deu para medir
      expect(await leveler.gainFor(tracks[0]), -4);
      // Biblioteca baixa (-30 LUFS): o pico da faixa é desconhecido, não sobe.
      for (final t in tracks.sublist(1)) {
        await db.saveLoudness(t.id, loudness: -30, truePeak: -20);
      }
      expect(await leveler.gainFor(tracks[0]), 0);
    });

    test('por álbum: a faixa sem medição já recebe o ganho do álbum', () async {
      await leveler.setMode(LevelingMode.album);
      await db.saveLoudness(tracks[1].id, loudness: -14, truePeak: -20);
      await db.saveLoudness(tracks[2].id, loudness: -14, truePeak: -20);
      expect(await leveler.gainFor(tracks[0]), -4);
    });

    test('a faixa que começa sem medição recebe o ganho quando a medição acaba', () async {
      for (var i = 1; i <= 3; i++) {
        await db.saveLoudness(tracks[i].id, loudness: -30, truePeak: -20);
      }
      final gate = Completer<void>();
      analyzer.gate = gate;
      await queue.playList(tracks.sublist(0, 1), start: 0);
      await queue.settled();
      await Future<void>.delayed(Duration.zero);
      expect(engine.gains.last, 0, reason: 'a típica (-30 LUFS) não sobe o volume');
      gate.complete();
      await settle();
      expect(engine.gains.last, -8, reason: 'faixa 0: -10 LUFS');
    });
  });
}

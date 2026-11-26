// SPDX-License-Identifier: GPL-3.0-or-later
import 'dart:typed_data';

import 'package:s3_harness/s3_harness.dart';
import 'package:test/test.dart';

final media = devTmp(r's3-media\gapless');

void main() {
  test('seno contínuo original: sem pausa e sem picos', () {
    final r = analyzeSine(readWav('$media\\full.wav'));
    expect(r['longestSilenceMs'] as double, lessThan(0.1));
    expect(r['maxResidualNearBoundary'] as double, lessThan(0.01));
    expect((r['deltaMs'] as double).abs(), lessThan(1.0));
  });

  test('duas partes coladas na amostra certa continuam contínuas', () {
    final a = readWav('$media\\part1.wav');
    final b = readWav('$media\\part2.wav');
    final joined = Float64List(a.left.length + b.left.length)
      ..setAll(0, a.left)
      ..setAll(a.left.length, b.left);
    final r = analyzeSine(WavData(a.sampleRate, a.channels, joined));
    expect(r['maxResidualNearBoundary'] as double, lessThan(0.01));
    expect(r['longestSilenceMs'] as double, lessThan(0.1));
  });

  test('arquivo de controle com pausa de 10 ms é detectado', () {
    final r = analyzeSine(readWav('$media\\control_gap10ms.wav'));
    expect(r['longestSilenceMs'] as double, closeTo(10, 0.5));
    expect(r['maxResidualNearBoundary'] as double, greaterThan(0.005));
    expect(r['spikesAbove0_005'] as int, greaterThan(0));
    expect(r['deltaMs'] as double, closeTo(10, 0.5));
  });
}

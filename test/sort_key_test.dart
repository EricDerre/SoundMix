// SPDX-License-Identifier: GPL-3.0-or-later
import 'package:flutter_test/flutter_test.dart';
import 'package:soundmix/core/text/sort_key.dart';

void main() {
  group('sortKey', () {
    test('tira acentos e maiúsculas', () {
      expect(sortKey('Água de Março'), 'agua de marco');
      expect(sortKey('JOÃO'), 'joao');
      expect(sortKey('Ñandú Œuvre Straße'), 'nandu oeuvre strasse');
    });

    test('ignora pontuação no começo e espaços nas pontas', () {
      expect(sortKey('  (Ao vivo) Canção'), 'ao vivo) cancao');
      expect(sortKey('"Ela"'), 'ela"');
    });

    test('nulo vira vazio', () => expect(sortKey(null), ''));
  });

  group('ftsQuery', () {
    test('cada palavra vira um prefixo entre aspas', () {
      expect(ftsQuery('sol  lua'), '"sol"* "lua"*');
    });

    test('aspas digitadas não quebram a consulta', () {
      expect(ftsQuery('a"b'), '"ab"*');
      expect(ftsQuery('  "  '), '');
    });
  });
}

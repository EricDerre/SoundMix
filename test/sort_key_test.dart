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

  group('albumKey', () {
    test('usa o artista do álbum quando existe', () {
      expect(albumKey(album: 'Álbum', albumArtist: 'Vários', folder: '/x'), 'album\u0001varios');
    });

    test('sem artista do álbum, a pasta separa álbuns de mesmo nome', () {
      expect(albumKey(album: 'Greatest Hits', folder: '/m/A'), isNot(albumKey(album: 'Greatest Hits', folder: '/m/B')));
    });

    test('sem nome de álbum, fica vazia', () => expect(albumKey(album: '  ', folder: '/x'), ''));
  });

  test('likePattern tira acentos e curingas digitados', () => expect(likePattern('Ação_100%'), '%acao100%'));
}

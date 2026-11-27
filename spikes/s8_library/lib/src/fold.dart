// SPDX-License-Identifier: GPL-3.0-or-later
// Chave de ordenação: minúsculas, sem acentos e sem pontuação no começo.
// "Água" fica junto de "agua", e "(Ao vivo)" entra no A.

const _accented = 'àáâãäåāăąçćĉčďđèéêëēĕėęěìíîïĩīĭįıñńņňòóôõöøōŏőùúûüũūŭůűųýÿŷžźżšśŝşğĝţťŧřŕľĺļłķ';
const _plain = 'aaaaaaaaaccccddeeeeeeeeeiiiiiiiiinnnnooooooooouuuuuuuuuuyyyzzzssssggtttrrllllk';

final Map<int, int> _fold = () {
  assert(_accented.runes.length == _plain.runes.length, 'tabelas de acentos com tamanhos diferentes');
  final from = _accented.runes.toList();
  final to = _plain.runes.toList();
  return {for (var i = 0; i < from.length; i++) from[i]: to[i]};
}();

final _leadingPunctuation = RegExp(r'^[^\p{L}\p{N}]+', unicode: true);

String sortKey(String? text) {
  if (text == null) return '';
  final lower = text.trim().toLowerCase().replaceFirst(_leadingPunctuation, '');
  final out = StringBuffer();
  for (final r in lower.runes) {
    switch (r) {
      case 0x00E6: // æ
        out.write('ae');
      case 0x0153: // œ
        out.write('oe');
      case 0x00DF: // ß
        out.write('ss');
      default:
        out.writeCharCode(_fold[r] ?? r);
    }
  }
  return out.toString();
}

// SPDX-License-Identifier: GPL-3.0-or-later
// Chave de ordenação e consulta de busca (validadas no spike S8, ADR 0006).

const _accented = 'àáâãäåāăąçćĉčďđèéêëēĕėęěìíîïĩīĭįıñńņňòóôõöøōŏőùúûüũūŭůűųýÿŷžźżšśŝşğĝţťŧřŕľĺļłķ';
const _plain = 'aaaaaaaaaccccddeeeeeeeeeiiiiiiiiinnnnooooooooouuuuuuuuuuyyyzzzssssggtttrrllllk';

final Map<int, int> _fold = () {
  final from = _accented.runes.toList();
  final to = _plain.runes.toList();
  assert(from.length == to.length, 'tabelas de acentos com tamanhos diferentes');
  return {for (var i = 0; i < from.length; i++) from[i]: to[i]};
}();

final _leadingPunctuation = RegExp(r'^[^\p{L}\p{N}]+', unicode: true);

/// Chave para ordenar textos em português: minúsculas, sem acentos e sem
/// pontuação no começo ("Água" fica junto de "agua", "(Ao vivo)" entra no A).
/// O NOCASE do SQLite só entende A–Z, por isso a chave é calculada aqui.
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

/// Consulta do FTS5 para o que a pessoa digitou: cada palavra vira um prefixo
/// entre aspas ("cora" acha "coração") e todas precisam aparecer. Devolve
/// vazio se não sobrar nenhuma palavra.
String ftsQuery(String input) => input
    .split(RegExp(r'\s+'))
    .map((w) => w.replaceAll('"', '').trim())
    .where((w) => w.isNotEmpty)
    .map((w) => '"$w"*')
    .join(' ');

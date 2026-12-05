/// Minúsculas y sin tildes, para buscar "cancion" y encontrar "Canción".
const _from = 'áàäâãåéèëêíìïîóòöôõúùüûñç';
const _to = 'aaaaaaeeeeiiiiooooouuuunc';

String normalizeText(String s) {
  final b = StringBuffer();
  for (final r in s.toLowerCase().runes) {
    final ch = String.fromCharCode(r);
    final i = _from.indexOf(ch);
    b.write(i >= 0 ? _to[i] : ch);
  }
  return b.toString();
}

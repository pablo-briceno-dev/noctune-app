import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/core/utils/text_normalize.dart';

class SearchResults {
  final List<Song> songs;
  final List<AlbumRow> albums;
  final List<ArtistRow> artists;

  const SearchResults({
    required this.songs,
    required this.albums,
    required this.artists,
  });

  static const empty = SearchResults(songs: [], albums: [], artists: []);
  bool get isEmpty => songs.isEmpty && albums.isEmpty && artists.isEmpty;
}

List<String> _tokens(String query) =>
    normalizeText(query)
        .split(RegExp(r'\s+'))
        .where((t) => t.isNotEmpty)
        .toList();

bool _matchesAll(String haystack, List<String> tokens) =>
    tokens.every(haystack.contains);

/// Todas las palabras deben aparecer (en título, artista o álbum), sin importar
/// tildes ni mayúsculas. Primero van las que empiezan por lo escrito.
List<Song> searchSongs(List<Song> all, String query, {int limit = 200}) {
  final tokens = _tokens(query);
  if (tokens.isEmpty) return const [];
  final scored = <({int score, Song song})>[];
  for (final s in all) {
    final title = normalizeText(s.title);
    final haystack =
        '$title ${normalizeText(s.artist ?? '')} ${normalizeText(s.album ?? '')}';
    if (!_matchesAll(haystack, tokens)) continue;
    final score = title.startsWith(tokens.first)
        ? 0
        : title.contains(tokens.first)
        ? 1
        : 2;
    scored.add((score: score, song: s));
  }
  scored.sort((a, b) {
    final c = a.score.compareTo(b.score);
    return c != 0
        ? c
        : normalizeText(a.song.title).compareTo(normalizeText(b.song.title));
  });
  return [for (final e in scored.take(limit)) e.song];
}

List<AlbumRow> searchAlbums(List<AlbumRow> all, String query) {
  final tokens = _tokens(query);
  if (tokens.isEmpty) return const [];
  return [
    for (final a in all)
      if (a.title != null &&
          _matchesAll(
            '${normalizeText(a.title!)} ${normalizeText(a.artist ?? '')}',
            tokens,
          ))
        a,
  ];
}

List<ArtistRow> searchArtists(List<ArtistRow> all, String query) {
  final tokens = _tokens(query);
  if (tokens.isEmpty) return const [];
  return [
    for (final a in all)
      if (a.name != null && _matchesAll(normalizeText(a.name!), tokens)) a,
  ];
}

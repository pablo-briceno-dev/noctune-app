import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/search/application/search_logic.dart';

/// Se calcula sobre las listas que ya están en memoria; Riverpod guarda el
/// resultado de cada consulta y solo lo recalcula si cambia la biblioteca.
final searchResultsProvider = Provider.autoDispose
    .family<SearchResults, String>((ref, query) {
      final songs = ref.watch(songsProvider).value ?? const <Song>[];
      final albums = ref.watch(albumsProvider).value ?? const <AlbumRow>[];
      final artists = ref.watch(artistsProvider).value ?? const <ArtistRow>[];
      return SearchResults(
        songs: searchSongs(songs, query),
        albums: searchAlbums(albums, query),
        artists: searchArtists(artists, query),
      );
    });

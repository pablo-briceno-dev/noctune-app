import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/database_providers.dart';

final favoriteIdsProvider = StreamProvider<Set<int>>(
  (ref) => ref.watch(favoritesDaoProvider).watchIds(),
);

final playlistsProvider = StreamProvider<List<Playlist>>(
  (ref) => ref.watch(playlistsDaoProvider).watchAll(),
);

final playlistSongsProvider = StreamProvider.family<List<Song>, int>(
  (ref, param) => ref.watch(playlistsDaoProvider).watchSongs(param),
);

final playlistEntriesProvider =
    StreamProvider.family<List<({PlaylistEntry entry, Song song})>, int>(
      (ref, param) => ref.watch(playlistsDaoProvider).watchEntries(param),
    );

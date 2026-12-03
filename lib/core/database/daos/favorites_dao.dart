import 'package:drift/drift.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/tables/favorite_table.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

part 'favorites_dao.g.dart';

@DriftAccessor(tables: [FavoritesTable, SongsTable])
class FavoritesDao extends DatabaseAccessor<AppDatabase>
    with _$FavoritesDaoMixin {
  FavoritesDao(super.attachedDatabase);

  Stream<Set<int>> watchIds() =>
      select(favoritesTable)
          .watch()
          .map((rows) => {for (final f in rows) f.songId});

  Stream<List<Song>> watchSongs() {
    final q = select(favoritesTable).join([
      innerJoin(songsTable, songsTable.id.equalsExp(favoritesTable.songId)),
    ])..orderBy([OrderingTerm.desc(favoritesTable.addedAt)]);
    return q.watch().map(
      (rows) => [for (final r in rows) r.readTable(songsTable)],
    );
  }

  Future<void> toggle(int songId) => transaction(() async {
    final removed = await (delete(
      favoritesTable,
    )..where((f) => f.songId.equals(songId))).go();
    if (removed == 0) {
      await into(favoritesTable)
          .insert(FavoritesTableCompanion.insert(songId: Value(songId)));
    }
  });
}

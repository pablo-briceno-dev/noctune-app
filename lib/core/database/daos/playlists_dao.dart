import 'package:drift/drift.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/tables/playlist_entry_table.dart';
import 'package:noctune/core/database/tables/playlist_table.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

part 'playlists_dao.g.dart';

@DriftAccessor(tables: [PlaylistsTable, PlaylistEntriesTable, SongsTable])
class PlaylistsDao extends DatabaseAccessor<AppDatabase>
    with _$PlaylistsDaoMixin {
  PlaylistsDao(super.attachedDatabase);

  Stream<List<Playlist>> watchAll() => (select(
    playlistsTable,
  )..orderBy([(p) => OrderingTerm.desc(p.updatedAt)])).watch();

  Future<int> create(String name) =>
      into(playlistsTable).insert(PlaylistsTableCompanion.insert(name: name));

  Future<void> rename(int id, String name) =>
      (update(playlistsTable)..where((p) => p.id.equals(id))).write(
        PlaylistsTableCompanion(
          name: Value(name),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<int> remove(int id) =>
      (delete(playlistsTable)..where((p) => p.id.equals(id))).go();

  Stream<List<Song>> watchSongs(int playlistId) {
    final q =
        select(playlistEntriesTable).join([
            innerJoin(
              songsTable,
              songsTable.id.equalsExp(playlistEntriesTable.songId),
            ),
          ])
          ..where(playlistEntriesTable.playlistId.equals(playlistId))
          ..orderBy([OrderingTerm.asc(playlistEntriesTable.position)]);
    return q.watch().map(
      (rows) => [for (final r in rows) r.readTable(songsTable)],
    );
  }

  /// Entradas con su canción, para poder quitar o reordenar por id de entrada
  Stream<List<({PlaylistEntry entry, Song song})>> watchEntries(
    int playlistId,
  ) {
    final q =
        select(playlistEntriesTable).join([
            innerJoin(
              songsTable,
              songsTable.id.equalsExp(playlistEntriesTable.songId),
            ),
          ])
          ..where(playlistEntriesTable.playlistId.equals(playlistId))
          ..orderBy([OrderingTerm.asc(playlistEntriesTable.position)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          (
            entry: r.readTable(playlistEntriesTable),
            song: r.readTable(songsTable),
          ),
      ],
    );
  }

  Future<List<PlaylistEntry>> entriesOf(int playlistId) =>
      (select(playlistEntriesTable)
            ..where((e) => e.playlistId.equals(playlistId))
            ..orderBy([(e) => OrderingTerm.asc(e.position)]))
          .get();

  Future<void> addSongs(int playlistId, List<int> songIds) =>
      transaction(() async {
        final maxPos = playlistEntriesTable.position.max();
        final row =
            await (selectOnly(playlistEntriesTable)
                  ..addColumns([maxPos])
                  ..where(playlistEntriesTable.playlistId.equals(playlistId)))
                .getSingle();
        var next = (row.read(maxPos) ?? -1) + 1;
        await batch(
          (b) => b.insertAll(playlistEntriesTable, [
            for (final id in songIds)
              PlaylistEntriesTableCompanion.insert(
                playlistId: playlistId,
                songId: id,
                position: next++,
              ),
          ]),
        );
        await _touch(playlistId);
      });

  Future<void> removeEntry(int entryId) =>
      (delete(playlistEntriesTable)..where((e) => e.id.equals(entryId))).go();

  /// [entryIdsInOrder]: ids de PlaylistEntry en el orden nuevo.
  Future<void> reorder(int playlistId, List<int> entryIdsInOrder) =>
      transaction(() async {
        for (var i = 0; i < entryIdsInOrder.length; i++) {
          await (update(playlistEntriesTable)..where(
                (e) =>
                    e.id.equals(entryIdsInOrder[i]) &
                    e.playlistId.equals(playlistId),
              ))
              .write(PlaylistEntriesTableCompanion(position: Value(i)));
        }
        await _touch(playlistId);
      });

  Future<void> _touch(int playlistId) =>
      (update(playlistsTable)..where((p) => p.id.equals(playlistId))).write(
        PlaylistsTableCompanion(updatedAt: Value(DateTime.now())),
      );
}

import 'package:drift/drift.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/tables/playback_state_row_table.dart';
import 'package:noctune/core/database/tables/queue_item_table.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

part 'queue_dao.g.dart';

@DriftAccessor(tables: [QueueItemsTable, PlaybackStatesTable, SongsTable])
class QueueDao extends DatabaseAccessor<AppDatabase> with _$QueueDaoMixin {
  QueueDao(super.attachedDatabase);

  Future<void> saveQueue(List<int> songIds) => transaction(() async {
        await delete(queueItemsTable).go();
        await batch((b) => b.insertAll(queueItemsTable, [
              for (var i = 0; i < songIds.length; i++)
                QueueItemsTableCompanion.insert(position: Value(i), songId: songIds[i]),
            ]));
      });

  Future<List<Song>> loadQueue() async {
    final q = select(queueItemsTable).join([
      innerJoin(songsTable, songsTable.id.equalsExp(queueItemsTable.songId)),
    ])
      ..orderBy([OrderingTerm.asc(queueItemsTable.position)]);
    final rows = await q.get();
    return [for (final r in rows) r.readTable(songsTable)];
  }

  Future<void> saveState({
    required int currentIndex,
    required int positionMs,
    required bool shuffle,
    required int loopMode,
  }) =>
      into(playbackStatesTable).insertOnConflictUpdate(
        PlaybackStatesTableCompanion(
          id: const Value(1),
          currentIndex: Value(currentIndex),
          positionMs: Value(positionMs),
          shuffle: Value(shuffle),
          loopMode: Value(loopMode),
          updatedAt: Value(DateTime.now()),
        ),
      );

  Future<PlaybackStateRow?> loadState() =>
      (select(playbackStatesTable)..where((s) => s.id.equals(1))).getSingleOrNull();
}

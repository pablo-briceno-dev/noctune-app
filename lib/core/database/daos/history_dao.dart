import 'package:drift/drift.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/tables/play_history_entry.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

part 'history_dao.g.dart';

@DriftAccessor(tables: [PlayHistoriesTable, SongsTable])
class HistoryDao extends DatabaseAccessor<AppDatabase> with _$HistoryDaoMixin {
  HistoryDao(super.attachedDatabase);

  Future<void> record(int songId, {int listenedMs = 0}) =>
      into(playHistoriesTable).insert(
        PlayHistoriesTableCompanion.insert(
          songId: songId,
          listenedMs: Value(listenedMs),
        ),
      );

  Stream<List<Song>> watchRecent({int limit = 50}) {
    final q =
        select(playHistoriesTable).join([
            innerJoin(
              songsTable,
              songsTable.id.equalsExp(playHistoriesTable.songId),
            ),
          ])
          ..orderBy([OrderingTerm.desc(playHistoriesTable.playedAt)])
          ..limit(limit);
    return q.watch().map(
      (rows) => [for (final r in rows) r.readTable(songsTable)],
    );
  }

  Future<List<({int songId, int plays})>> topSongs({int limit = 20}) async {
    final plays = playHistoriesTable.songId.count();
    final q = selectOnly(playHistoriesTable)
      ..addColumns([playHistoriesTable.songId, plays])
      ..groupBy([playHistoriesTable.songId])
      ..orderBy([OrderingTerm.desc(plays)])
      ..limit(limit);
    final rows = await q.get();
    return [
      for (final r in rows)
        (songId: r.read(playHistoriesTable.songId)!, plays: r.read(plays) ?? 0),
    ];
  }
}

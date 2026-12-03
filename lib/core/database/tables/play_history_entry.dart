import 'package:drift/drift.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

@DataClassName('PlayHistoryEntry')
class PlayHistoriesTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get songId =>
      integer().references(SongsTable, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get playedAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get listenedMs => integer().withDefault(const Constant(0))();
}
import 'package:drift/drift.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

@DataClassName('QueueItem')
class QueueItemsTable extends Table {
  IntColumn get position => integer()();
  IntColumn get songId =>
      integer().references(SongsTable, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {position};
}
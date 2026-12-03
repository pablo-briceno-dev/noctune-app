import 'package:drift/drift.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

@DataClassName('Favorite')
class FavoritesTable extends Table {
  IntColumn get songId =>
      integer().references(SongsTable, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {songId};
}

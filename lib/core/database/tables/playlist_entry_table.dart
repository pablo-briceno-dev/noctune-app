import 'package:drift/drift.dart';
import 'package:noctune/core/database/tables/playlist_table.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

@DataClassName('PlaylistEntry')
class PlaylistEntriesTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId =>
      integer().references(PlaylistsTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get songId =>
      integer().references(SongsTable, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
}
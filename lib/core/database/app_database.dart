import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:noctune/core/database/daos/favorites_dao.dart';
import 'package:noctune/core/database/daos/history_dao.dart';
import 'package:noctune/core/database/daos/playlists_dao.dart';
import 'package:noctune/core/database/daos/queue_dao.dart';
import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/core/database/tables/excluded_folder_table.dart';
import 'package:noctune/core/database/tables/favorite_table.dart';
import 'package:noctune/core/database/tables/play_history_entry.dart';
import 'package:noctune/core/database/tables/playback_state_row_table.dart';
import 'package:noctune/core/database/tables/playlist_entry_table.dart';
import 'package:noctune/core/database/tables/playlist_table.dart';
import 'package:noctune/core/database/tables/queue_item_table.dart';
import 'package:noctune/core/database/tables/skipped_files_table.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    SongsTable,
    PlaylistsTable,
    PlaylistEntriesTable,
    FavoritesTable,
    PlayHistoriesTable,
    QueueItemsTable,
    PlaybackStatesTable,
    ExcludedFoldersTable,
    SkippedFilesTable,
  ],
  daos: [SongsDao, PlaylistsDao, FavoritesDao, QueueDao, HistoryDao],
)
class AppDatabase extends _$AppDatabase {
  /// En pruebas se pasa un executor en memoria.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'noctune'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Migraciones futuras, una por versión:
      // if (from < 2) await m.addColumn(songs, songs.nuevaColumna);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

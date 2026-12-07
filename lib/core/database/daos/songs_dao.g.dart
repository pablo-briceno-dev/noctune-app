// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'songs_dao.dart';

// ignore_for_file: type=lint
mixin _$SongsDaoMixin on DatabaseAccessor<AppDatabase> {
  $SongsTableTable get songsTable => attachedDatabase.songsTable;
  $ExcludedFoldersTableTable get excludedFoldersTable =>
      attachedDatabase.excludedFoldersTable;
  $SkippedFilesTableTable get skippedFilesTable =>
      attachedDatabase.skippedFilesTable;
  SongsDaoManager get managers => SongsDaoManager(this);
}

class SongsDaoManager {
  final _$SongsDaoMixin _db;
  SongsDaoManager(this._db);
  $$SongsTableTableTableManager get songsTable =>
      $$SongsTableTableTableManager(_db.attachedDatabase, _db.songsTable);
  $$ExcludedFoldersTableTableTableManager get excludedFoldersTable =>
      $$ExcludedFoldersTableTableTableManager(
        _db.attachedDatabase,
        _db.excludedFoldersTable,
      );
  $$SkippedFilesTableTableTableManager get skippedFilesTable =>
      $$SkippedFilesTableTableTableManager(
        _db.attachedDatabase,
        _db.skippedFilesTable,
      );
}

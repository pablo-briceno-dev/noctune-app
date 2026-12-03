// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_dao.dart';

// ignore_for_file: type=lint
mixin _$HistoryDaoMixin on DatabaseAccessor<AppDatabase> {
  $SongsTableTable get songsTable => attachedDatabase.songsTable;
  $PlayHistoriesTableTable get playHistoriesTable =>
      attachedDatabase.playHistoriesTable;
  HistoryDaoManager get managers => HistoryDaoManager(this);
}

class HistoryDaoManager {
  final _$HistoryDaoMixin _db;
  HistoryDaoManager(this._db);
  $$SongsTableTableTableManager get songsTable =>
      $$SongsTableTableTableManager(_db.attachedDatabase, _db.songsTable);
  $$PlayHistoriesTableTableTableManager get playHistoriesTable =>
      $$PlayHistoriesTableTableTableManager(
        _db.attachedDatabase,
        _db.playHistoriesTable,
      );
}

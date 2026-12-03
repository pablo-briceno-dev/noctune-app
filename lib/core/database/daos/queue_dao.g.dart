// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'queue_dao.dart';

// ignore_for_file: type=lint
mixin _$QueueDaoMixin on DatabaseAccessor<AppDatabase> {
  $SongsTableTable get songsTable => attachedDatabase.songsTable;
  $QueueItemsTableTable get queueItemsTable => attachedDatabase.queueItemsTable;
  $PlaybackStatesTableTable get playbackStatesTable =>
      attachedDatabase.playbackStatesTable;
  QueueDaoManager get managers => QueueDaoManager(this);
}

class QueueDaoManager {
  final _$QueueDaoMixin _db;
  QueueDaoManager(this._db);
  $$SongsTableTableTableManager get songsTable =>
      $$SongsTableTableTableManager(_db.attachedDatabase, _db.songsTable);
  $$QueueItemsTableTableTableManager get queueItemsTable =>
      $$QueueItemsTableTableTableManager(
        _db.attachedDatabase,
        _db.queueItemsTable,
      );
  $$PlaybackStatesTableTableTableManager get playbackStatesTable =>
      $$PlaybackStatesTableTableTableManager(
        _db.attachedDatabase,
        _db.playbackStatesTable,
      );
}

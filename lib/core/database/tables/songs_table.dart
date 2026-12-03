import 'package:drift/drift.dart';

@DataClassName('Song')
@TableIndex(name: 'songs_album_idx', columns: {#album})
@TableIndex(name: 'songs_artist_idx', columns: {#artist})
@TableIndex(name: 'songs_folder_idx', columns: {#folderPath})
class SongsTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get path => text().unique()();
  IntColumn get mediaStoreId => integer().nullable()(); // Android
  TextColumn get title => text()();
  TextColumn get artist => text().nullable()();
  TextColumn get album => text().nullable()();
  TextColumn get albumArtist => text().nullable()();
  TextColumn get genre => text().nullable()();
  IntColumn get trackNumber => integer().nullable()();
  IntColumn get year => integer().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  TextColumn get folderPath => text()();
  TextColumn get mimeType => text().nullable()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  // Para el escaneo incremental: solo se relee si cambió.
  IntColumn get fileModifiedMs => integer().withDefault(const Constant(0))();
  TextColumn get artworkPath => text().nullable()();
  DateTimeColumn get dateAdded => dateTime().withDefault(currentDateAndTime)();
}

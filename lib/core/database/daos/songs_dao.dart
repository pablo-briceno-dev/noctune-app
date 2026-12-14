import 'package:drift/drift.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/tables/excluded_folder_table.dart';
import 'package:noctune/core/database/tables/skipped_files_table.dart';
import 'package:noctune/core/database/tables/songs_table.dart';

part 'songs_dao.g.dart';

class AlbumRow {
  final String? title; // null = álbum desconocido
  final String? artist;
  final int songCount;
  final int? year;
  final String? artworkPath;

  const AlbumRow({
    required this.title,
    required this.artist,
    required this.songCount,
    required this.year,
    required this.artworkPath,
  });
}

class FolderRow {
  final String path;
  final int songCount;

  const FolderRow({required this.path, required this.songCount});
}

class SongFingerprint {
  final int id;
  final int size;
  final int modifiedMs;
  final int durationMs;

  const SongFingerprint({
    required this.id,
    required this.size,
    required this.modifiedMs,
    required this.durationMs,
  });
}

class SkipFingerprint {
  final int size;
  final int modifiedMs;
  final int durationMs;

  const SkipFingerprint({
    required this.size,
    required this.modifiedMs,
    required this.durationMs,
  });
}

class ArtistRow {
  final String? name; // null = artista desconocido
  final int songCount;
  final int albumCount;

  const ArtistRow({
    required this.name,
    required this.songCount,
    required this.albumCount,
  });
}

@DriftAccessor(tables: [SongsTable, ExcludedFoldersTable, SkippedFilesTable])
class SongsDao extends DatabaseAccessor<AppDatabase> with _$SongsDaoMixin {
  SongsDao(super.attachedDatabase);

  Future<List<Song>> getAll() =>
      (select(songsTable)..orderBy([(s) => OrderingTerm.asc(s.title)])).get();

  Stream<List<Song>> watchAll() =>
      (select(songsTable)..orderBy([(s) => OrderingTerm.asc(s.title)])).watch();

  Stream<List<Song>> watchByAlbum(String? album) {
    final q = select(songsTable)
      ..where((s) => album == null ? s.album.isNull() : s.album.equals(album))
      ..orderBy([
        (s) => OrderingTerm.asc(s.trackNumber),
        (s) => OrderingTerm.asc(s.title),
      ]);
    return q.watch();
  }

  Stream<List<Song>> watchByArtist(String? artist) {
    final q = select(songsTable)
      ..where(
        (s) => artist == null ? s.artist.isNull() : s.artist.equals(artist),
      )
      ..orderBy([(s) => OrderingTerm.asc(s.title)]);
    return q.watch();
  }

  Stream<List<Song>> watchByFolder(String folderPath) {
    final q = select(songsTable)
      ..where((s) => s.folderPath.equals(folderPath))
      ..orderBy([(s) => OrderingTerm.asc(s.title)]);
    return q.watch();
  }

  Stream<List<Song>> search(String query) {
    final q = select(songsTable)
      ..where(
        (s) =>
            s.title.contains(query) |
            s.artist.contains(query) |
            s.album.contains(query),
      )
      ..orderBy([(s) => OrderingTerm.asc(s.title)])
      ..limit(100);
    return q.watch();
  }

  Stream<List<AlbumRow>> watchAlbums() {
    final count = songsTable.id.count();
    final year = songsTable.year.max();
    final art = songsTable.artworkPath.max();
    final q = selectOnly(songsTable)
      ..addColumns([songsTable.album, songsTable.albumArtist, count, year, art])
      ..groupBy([songsTable.album, songsTable.albumArtist])
      ..orderBy([OrderingTerm.asc(songsTable.album)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          AlbumRow(
            title: r.read(songsTable.album),
            artist: r.read(songsTable.albumArtist),
            songCount: r.read(count) ?? 0,
            year: r.read(year),
            artworkPath: r.read(art),
          ),
      ],
    );
  }

  Stream<List<ArtistRow>> watchArtists() {
    final count = songsTable.id.count();
    final albums = songsTable.album.count(distinct: true);
    final q = selectOnly(songsTable)
      ..addColumns([songsTable.artist, count, albums])
      ..groupBy([songsTable.artist])
      ..orderBy([OrderingTerm.asc(songsTable.artist)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          ArtistRow(
            name: r.read(songsTable.artist),
            songCount: r.read(count) ?? 0,
            albumCount: r.read(albums) ?? 0,
          ),
      ],
    );
  }

  /// Inserta o actualiza por ruta (única). Es la operación del escáner.
  Future<void> upsertAll(List<SongsTableCompanion> rows) => batch((b) {
    for (final r in rows) {
      b.insert(
        songsTable,
        r,
        onConflict: DoUpdate((_) => r, target: [songsTable.path]),
      );
    }
  });

  Future<int> deleteByIds(List<int> ids) =>
      (delete(songsTable)..where((s) => s.id.isIn(ids))).go();

  /// Borra lo que ya no existe en disco tras un escaneo completo.
  Future<int> deleteNotIn(Set<String> existingPaths) =>
      (delete(songsTable)..where((s) => s.path.isNotIn(existingPaths))).go();

  /// Ruta -> (id, tamaño, fecha) para el escaneo incremental.
  Future<Map<String, SongFingerprint>> fingerprints() async {
    final rows =
        await (selectOnly(songsTable)..addColumns([
              songsTable.id,
              songsTable.path,
              songsTable.fileSize,
              songsTable.fileModifiedMs,
              songsTable.durationMs,
            ]))
            .get();
    return {
      for (final r in rows)
        r.read(songsTable.path)!: SongFingerprint(
          id: r.read(songsTable.id)!,
          size: r.read(songsTable.fileSize) ?? 0,
          modifiedMs: r.read(songsTable.fileModifiedMs) ?? 0,
          durationMs: r.read(songsTable.durationMs) ?? 0,
        ),
    };
  }

  Stream<List<FolderRow>> watchFolders() {
    final count = songsTable.id.count();
    final q = selectOnly(songsTable)
      ..addColumns([songsTable.folderPath, count])
      ..groupBy([songsTable.folderPath])
      ..orderBy([OrderingTerm.asc(songsTable.folderPath)]);
    return q.watch().map(
      (rows) => [
        for (final r in rows)
          FolderRow(
            path: r.read(songsTable.folderPath)!,
            songCount: r.read(count) ?? 0,
          ),
      ],
    );
  }

  Future<int> count() async {
    final c = songsTable.id.count();
    final row = await (selectOnly(songsTable)..addColumns([c])).getSingle();
    return row.read(c) ?? 0;
  }

  // Archivos bajo la duración mínima
  Future<Map<String, SkipFingerprint>> skippedFingerprints() async {
    final rows = await select(skippedFilesTable).get();
    return {
      for (final r in rows)
        r.path: SkipFingerprint(
          size: r.fileSize,
          modifiedMs: r.fileModifiedMs,
          durationMs: r.durationMs,
        ),
    };
  }

  Future<void> upsertSkipped(List<SkippedFilesTableCompanion> rows) =>
      batch((b) {
        for (final r in rows) {
          b.insert(skippedFilesTable, r, mode: InsertMode.insertOrReplace);
        }
      });

  Future<int> deleteSkippedByPaths(List<String> paths) =>
      (delete(skippedFilesTable)..where((s) => s.path.isIn(paths))).go();

  Future<int> deleteByPaths(List<String> paths) =>
      (delete(songsTable)..where((s) => s.path.isIn(paths))).go();

  // Carpetas excluidas
  Stream<List<String>> watchExcluded() =>
      select(excludedFoldersTable)
          .watch()
          .map((rows) => [for (final r in rows) r.path]);

  Future<void> addExcluded(String path) => into(excludedFoldersTable).insert(
    ExcludedFoldersTableCompanion.insert(path: path),
    mode: InsertMode.insertOrIgnore,
  );

  Future<int> removeExcluded(String path) =>
      (delete(excludedFoldersTable)..where((f) => f.path.equals(path))).go();
}

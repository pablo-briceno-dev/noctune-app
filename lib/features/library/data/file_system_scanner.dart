import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/features/library/data/scan_isolate.dart';
import 'package:noctune/features/library/domain/library_scanner.dart';
import 'package:noctune/features/library/domain/scan_plan.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FileSystemScanner implements LibraryScanner {
  final SongsDao _songs;

  FileSystemScanner(this._songs);

  static const _batchSize = 40;

  @override
  Stream<ScanProgress> scan({
    required List<String> roots,
    required List<String> excluded,
    bool ignoreAppFolders = true,
    int minDurationMs = 0,
    bool full = false,
  }) async* {
    yield const ScanProgress(ScanPhase.walking);
    final found = await walkRoots(
      roots,
      excluded,
      ignoreAppFolders: ignoreAppFolders,
    );
    final songs = await _songs.fingerprints();
    final skips = await _songs.skippedFingerprints();
    final plan = planScan(
      found: found,
      songs: songs,
      skips: skips,
      minMs: minDurationMs,
      full: full,
    );

    // Canciones ya guardadas que ahora quedan bajo la duración mínima.
    for (var i = 0; i < plan.demoted.length; i += 200) {
      final chunk = plan.demoted.sublist(
        i,
        math.min(i + 200, plan.demoted.length),
      );
      await _songs.deleteByIds([for (final d in chunk) d.id]);
      await _songs.upsertSkipped([
        for (final d in chunk)
          _skip(d.path, d.size, d.modifiedMs, d.durationMs),
      ]);
    }

    final support = await getApplicationSupportDirectory();
    final coversDir = p.join(support.path, 'covers');
    final toRead = plan.toRead;

    var done = 0;
    yield ScanProgress(ScanPhase.reading, done: 0, total: toRead.length);
    for (var i = 0; i < toRead.length; i += _batchSize) {
      final chunk = toRead.sublist(i, math.min(i + _batchSize, toRead.length));
      final tracks = await readBatchInIsolate(chunk, coversDir);

      final keep = <ScannedTrack>[];
      final reject = <ScannedTrack>[];
      for (final t in tracks) {
        final tooShort =
            minDurationMs > 0 &&
            t.durationMs > 0 &&
            t.durationMs < minDurationMs;
        (tooShort ? reject : keep).add(t);
      }
      if (keep.isNotEmpty) {
        await _songs.upsertAll([for (final t in keep) _toCompanion(t)]);
        await _songs.deleteSkippedByPaths([for (final t in keep) t.path]);
      }
      if (reject.isNotEmpty) {
        await _songs.deleteByPaths([for (final t in reject) t.path]);
        await _songs.upsertSkipped([
          for (final t in reject)
            _skip(t.path, t.fileSize, t.fileModifiedMs, t.durationMs),
        ]);
      }
      done += chunk.length;
      yield ScanProgress(ScanPhase.reading, done: done, total: toRead.length);
    }

    // Limpieza de lo que ya no existe o quedó excluido. Si no se encontró
    // nada, se asume un problema de permisos o de almacenamiento y no se borra.
    if (found.isNotEmpty) {
      final foundPaths = {for (final f in found) f.path};
      final staleSongs = [
        for (final e in songs.entries)
          if (!foundPaths.contains(e.key)) e.value.id,
      ];
      for (var i = 0; i < staleSongs.length; i += 500) {
        await _songs.deleteByIds(
          staleSongs.sublist(i, math.min(i + 500, staleSongs.length)),
        );
      }
      final staleSkips = [
        for (final k in skips.keys)
          if (!foundPaths.contains(k)) k,
      ];
      for (var i = 0; i < staleSkips.length; i += 500) {
        await _songs.deleteSkippedByPaths(
          staleSkips.sublist(i, math.min(i + 500, staleSkips.length)),
        );
      }
    }
    yield ScanProgress(ScanPhase.done, done: found.length, total: found.length);
  }

  SkippedFilesTableCompanion _skip(
    String path,
    int size,
    int modifiedMs,
    int durationMs,
  ) => SkippedFilesTableCompanion.insert(
    path: path,
    fileSize: Value(size),
    fileModifiedMs: Value(modifiedMs),
    durationMs: Value(durationMs),
  );

  SongsTableCompanion _toCompanion(ScannedTrack t) =>
      SongsTableCompanion.insert(
        path: t.path,
        title: t.title,
        folderPath: t.folderPath,
        artist: Value(t.artist),
        album: Value(t.album),
        genre: Value(t.genre),
        trackNumber: Value(t.trackNumber),
        year: Value(t.year),
        durationMs: Value(t.durationMs),
        fileSize: Value(t.fileSize),
        fileModifiedMs: Value(t.fileModifiedMs),
        artworkPath: Value(t.artworkPath),
      );
}

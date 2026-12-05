import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/features/library/data/scan_isolate.dart';
import 'package:noctune/features/library/domain/library_scanner.dart';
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
    bool full = false,
  }) async* {
    yield const ScanProgress(ScanPhase.walking);
    final found = await walkRoots(roots, excluded);
    final known = await _songs.fingerprints();

    // Escaneo incremental: solo se relee lo nuevo o modificado.
    final toRead = [
      for (final f in found)
        if (full || _changed(known[f.path], f)) f,
    ];

    final support = await getApplicationSupportDirectory();
    final coversDir = p.join(support.path, 'covers');

    var done = 0;
    yield ScanProgress(ScanPhase.reading, done: 0, total: toRead.length);
    for (var i = 0; i < toRead.length; i += _batchSize) {
      final chunk = toRead.sublist(i, math.min(i + _batchSize, toRead.length));
      final tracks = await readBatchInIsolate(chunk, coversDir);
      await _songs.upsertAll([for (final t in tracks) _toCompanion(t)]);
      done += chunk.length;
      yield ScanProgress(ScanPhase.reading, done: done, total: toRead.length);
    }

    // Limpieza de lo que ya no existe. Si no se encontró nada, se asume que
    // hay un problema de permisos o de almacenamiento y no se borra.
    if (found.isNotEmpty) {
      final foundPaths = {for (final f in found) f.path};
      final stale = [
        for (final e in known.entries)
          if (!foundPaths.contains(e.key)) e.value.id,
      ];
      for (var i = 0; i < stale.length; i += 500) {
        await _songs.deleteByIds(
          stale.sublist(i, math.min(i + 500, stale.length)),
        );
      }
    }
    yield ScanProgress(ScanPhase.done, done: found.length, total: found.length);
  }

  bool _changed(SongFingerprint? old, FoundFile f) =>
      old == null || old.size != f.size || old.modifiedMs != f.modifiedMs;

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

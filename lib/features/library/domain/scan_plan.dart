import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/features/library/data/scan_isolate.dart';

class DemotedSong {
  final int id;
  final String path;
  final int size;
  final int modifiedMs;
  final int durationMs;

  const DemotedSong(
    this.id,
    this.path,
    this.size,
    this.modifiedMs,
    this.durationMs,
  );
}

class ScanPlan {
  /// Archivos que hay que leer (nuevas, modificados o que ahora sí cumplen)
  final List<FoundFile> toRead;

  /// Canciones ya guardadas que ahora quedan bajo el mínimo
  final List<DemotedSong> demoted;

  const ScanPlan({required this.toRead, required this.demoted});
}

/// Decide qué hacer con cada archivo encontrado, sin tocar el disco.
/// Con una duración desconocida (0) la canción se conserva
ScanPlan planScan({
  required List<FoundFile> found,
  required Map<String, SongFingerprint> songs,
  required Map<String, SkipFingerprint> skips,
  required int minMs,
  bool full = false,
}) {
  final toRead = <FoundFile>[];
  final demoted = <DemotedSong>[];
  for (final f in found) {
    if (full) {
      toRead.add(f);
      continue;
    }
    final song = songs[f.path];
    if (song != null &&
        song.size == f.size &&
        song.modifiedMs == f.modifiedMs) {
      if (minMs > 0 && song.durationMs > 0 && song.durationMs < minMs) {
        demoted.add(
          DemotedSong(song.id, f.path, f.size, f.modifiedMs, song.durationMs),
        );
      }
      continue;
    }
    final skip = skips[f.path];
    if (skip != null &&
        skip.size == f.size &&
        skip.modifiedMs == f.modifiedMs) {
      // Ya se sabe que es corto. Solo se relee si el mínimo bajó y ahora cumple
      if (minMs <= 0 || skip.durationMs >= minMs) toRead.add(f);
      continue;
    }
    toRead.add(f);
  }
  return ScanPlan(toRead: toRead, demoted: demoted);
}

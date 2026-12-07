enum ScanPhase { walking, reading, done }

class ScanProgress {
  final ScanPhase phase;
  final int done;
  final int total;

  const ScanProgress(this.phase, {this.done = 0, this.total = 0});
}

/// Contrato del escáner. Hoy hay una implementación sobre el sistema de
/// archivos (Android, Windows y Linux).
abstract class LibraryScanner {
  Stream<ScanProgress> scan({
    required List<String> roots,
    required List<String> excluded,
    bool ignoreAppFolders = true,
    int minDurationMs = 0,
    bool full = false,
  });
}

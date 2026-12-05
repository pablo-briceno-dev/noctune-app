enum ScanPhase { walking, reading, done }

class ScanProgress {
  final ScanPhase phase;
  final int done;
  final int total;

  const ScanProgress(this.phase, {this.done = 0, this.total = 0});
}

/// Contrato del escáner. Hoy hay una implementación sobre el sistema de
/// archivos (Android, Windows y Linux); si hiciera falta MediaStore o iOS,
/// se añade otra sin tocar el resto de la app
abstract class LibraryScanner {
  Stream<ScanProgress> scan({
    required List<String> roots,
    required List<String> excluded,
    bool full = false,
  });
}

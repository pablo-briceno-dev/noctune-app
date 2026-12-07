import 'dart:io';

import 'package:path/path.dart' as p;

/// Raíces para "escanear todo el dispositivo".
/// Android: almacenamiento interno y tarjetas SD. Escritorio: la carpeta personal
Future<List<String>> deviceRoots() async {
  if (Platform.isAndroid) {
    final roots = <String>['/storage/emulated/0'];
    try {
      await for (final e in Directory('/storage').list(followLinks: false)) {
        final name = p.basename(e.path);
        if (e is Directory && name != 'emulated' && name != 'self') {
          roots.add(e.path);
        }
      }
    } catch (_) {}
    return roots;
  }
  final home =
      Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
  return home == null ? [] : [home];
}

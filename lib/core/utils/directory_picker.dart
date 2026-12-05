import 'package:file_picker/file_picker.dart';

/// La carpeta elegida existe pero no es una ruta que la app pueda leer
/// (por ejemplo, una carpeta de Google Drive)
class UnsupportedFolderException implements Exception {
  final Uri uri;

  const UnsupportedFolderException(this.uri);

  @override
  String toString() => 'UnsupportedFolderException($uri)';
}

/// Elige una carpeta con FilePicker.pickDirectory() y la devuelve como ruta
/// del sistema de archivos, que es lo que usa el escáner (dart:io).
/// - null: el usuario canceló
/// - UnsupportedFolderException: la carpeta no se puede convertir a una ruta
Future<String?> pickMusicFolder() async {
  final Uri? uri = await FilePicker.pickDirectory();
  if (uri == null) return null;
  final path = directoryUriToPath(uri);
  if (path == null) throw UnsupportedFolderException(uri);
  return path;
}

/// Convierte el resultado de pickDirectory() en una ruta.
/// - Escritorio: file:///home/u/Music -> /home/u/Music
/// - Android (almacenamiento interno o tarjeta SD):
///   content://com.android.externalstorage.documents/tree/primary%3AMusic
///   -> /storage/emulated/0/Music
/// La lectura de archivos funciona con el permiso de audio que ya pide la app;
/// no hace falta el permiso por URI de SAF.
String? directoryUriToPath(Uri uri) {
  if (uri.scheme == 'file') return uri.toFilePath();
  if (uri.scheme != 'content') return null;
  if (uri.authority != 'com.android.externalstorage.documents') return null;

  final segs = uri.pathSegments;
  final tree = segs.indexOf('tree');
  if (tree < 0 || tree + 1 >= segs.length) return null;
  final doc = segs.indexOf('document');
  final id = (doc >= 0 && doc + 1 < segs.length)
      ? segs[doc + 1]
      : segs[tree + 1];
  final colon = id.indexOf(':');
  if (colon < 0) return null;
  final volume = id.substring(0, colon);
  final rel = id.substring(colon + 1);
  final root = volume == 'primary' ? '/storage/emulated/0' : '/storage/$volume';
  return rel.isEmpty ? root : '$root/$rel';
}

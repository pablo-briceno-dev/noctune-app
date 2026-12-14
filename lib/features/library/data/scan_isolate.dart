import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:path/path.dart' as p;

const audioExtensions = {
  '.mp3',
  '.m4a',
  '.aac',
  '.flac',
  '.ogg',
  '.oga',
  '.opus',
  '.wav',
  '.aif',
  '.aiff',
  '.ape',
  '.mka',
};

class FoundFile {
  final String path;
  final int size;
  final int modifiedMs;

  const FoundFile(this.path, this.size, this.modifiedMs);
}

class ScannedTrack {
  final String path;
  final String title;
  final String? artist;
  final String? album;
  final String? genre;
  final int? trackNumber;
  final int? year;
  final int durationMs;
  final String folderPath;
  final int fileSize;
  final int fileModifiedMs;
  final String? artworkPath;

  const ScannedTrack({
    required this.path,
    required this.title,
    required this.durationMs,
    required this.folderPath,
    required this.fileSize,
    required this.fileModifiedMs,
    this.artist,
    this.album,
    this.genre,
    this.trackNumber,
    this.year,
    this.artworkPath,
  });
}

/// Recorre las carpetas en un isolate para no bloquear la interfaz.
Future<List<FoundFile>> walkRoots(
  List<String> roots,
  List<String> excluded, {
  bool ignoreAppFolders = false,
}) => Isolate.run(() => _walk(roots, excluded, ignoreAppFolders));

/// Lee etiquetas y carátulas de un lote de archivos, también en un isolate.
Future<List<ScannedTrack>> readBatchInIsolate(
  List<FoundFile> files,
  String coversDir,
) => Isolate.run(() => _readBatch(files, coversDir));

/// Carpetas de apps de mensajería y del sistema cuyo audio no es música.
bool isAppFolderName(String name) {
  final n = name.toLowerCase();
  return n.startsWith('whatsapp') ||
      n.startsWith('telegram') ||
      const {
        'signal',
        'viber',
        'wechat',
        'messenger',
        'instagram',
        'snapchat',
        'tiktok',
        'facebook',
        'discord',
        'ringtones',
        'notifications',
        'alarms',
        'recordings',
        'voice recorder',
        'sound recorder',
        'call recordings',
      }.contains(n);
}

const _skipDirNames = {
  'node_modules',
  'AppData',
  r'$RECYCLE.BIN',
  'System Volume Information',
};

/// Recorrido propio (en vez de recursive: true) para PODAR: las carpetas
/// excluidas, ocultas, de apps y con .nomedia no se recorren, así que escanear
/// todo el dispositivo no entra en WhatsApp ni en Android/.
Future<List<FoundFile>> _walk(
  List<String> roots,
  List<String> excluded,
  bool ignoreApp,
) async {
  final found = <String, FoundFile>{};
  final rootSet = roots.toSet();
  final visited = <String>{};
  bool isExcluded(String path) =>
      excluded.any((e) => path == e || p.isWithin(e, path));

  for (final root in roots) {
    if (isExcluded(root)) continue;
    final stack = <String>[root];
    while (stack.isNotEmpty) {
      final dirPath = stack.removeLast();
      if (!visited.add(dirPath)) continue;

      final files = <File>[];
      final subdirs = <String>[];
      var noMedia = false;
      try {
        final stream = Directory(dirPath)
            .list(followLinks: false)
            .handleError((Object _) {});
        await for (final e in stream) {
          final name = p.basename(e.path);
          if (e is File) {
            if (name == '.nomedia') {
              noMedia = true;
            } else {
              files.add(e);
            }
          } else if (e is Directory) {
            subdirs.add(e.path);
          }
        }
      } catch (_) {
        continue;
      }
      if (noMedia) {
        continue; // Android: .nomedia ignora la carpeta y sus subcarpetas
      }

      for (final f in files) {
        final name = p.basename(f.path);
        if (name.startsWith('.')) continue;
        if (!audioExtensions.contains(p.extension(name).toLowerCase())) {
          continue;
        }
        try {
          final st = f.statSync();
          found[f.path] = FoundFile(
            f.path,
            st.size,
            st.modified.millisecondsSinceEpoch,
          );
        } catch (_) {}
      }
      for (final d in subdirs) {
        final name = p.basename(d);
        if (name.startsWith('.')) continue;
        if (_skipDirNames.contains(name)) continue;
        if (name == 'Android' && rootSet.contains(dirPath)) continue;
        if (ignoreApp && isAppFolderName(name)) continue;
        if (isExcluded(d)) continue;
        stack.add(d);
      }
    }
  }
  return found.values.toList();
}

List<ScannedTrack> _readBatch(List<FoundFile> files, String coversDir) {
  Directory(coversDir).createSync(recursive: true);
  final out = <ScannedTrack>[];
  for (final f in files) {
    String? title, artist, album, genre, artwork;
    int? trackNumber, year;
    var durationMs = 0;
    try {
      final md = readMetadata(File(f.path), getImage: true);
      title = _clean(md.title);
      artist = _clean(md.artist);
      album = _clean(md.album);
      trackNumber = md.trackNumber;
      year = md.year?.year;
      durationMs = md.duration?.inMilliseconds ?? 0;
      if (md.genres.isNotEmpty) genre = _clean(md.genres.first);
      if (md.pictures.isNotEmpty) {
        final pic = md.pictures.first;
        final key = album == null ? f.path : '${artist ?? ''}|$album';
        artwork = _saveCover(pic.bytes, pic.mimetype, key, coversDir);
      }
    } catch (_) {
      // Formato sin etiquetas o archivo dañado: se usa el nombre del archivo.
    }
    artwork ??= _folderCover(p.dirname(f.path), coversDir);
    out.add(
      ScannedTrack(
        path: f.path,
        title: title ?? p.basenameWithoutExtension(f.path),
        artist: artist,
        album: album,
        genre: genre,
        trackNumber: trackNumber,
        year: year,
        durationMs: durationMs,
        folderPath: p.dirname(f.path),
        fileSize: f.size,
        fileModifiedMs: f.modifiedMs,
        artworkPath: artwork,
      ),
    );
  }
  return out;
}

String? _clean(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

/// Una carátula por álbum: el nombre sale de un hash estable de la clave.
String? _saveCover(List<int> bytes, String mime, String key, String dir) {
  if (bytes.isEmpty) return null;
  final ext = mime.toLowerCase().contains('png') ? 'png' : 'jpg';
  final file = File(p.join(dir, '${_hash(key)}.$ext'));
  if (!file.existsSync()) file.writeAsBytesSync(bytes);
  return file.path;
}

/// Busca cover.jpg y similares. Se COPIA a la carpeta de la app: así el
/// servicio de notificaciones también puede leerla, y si Android no deja leer
/// la imagen (permiso de imágenes), simplemente se omite.
String? _folderCover(String folder, String coversDir) {
  const names = [
    'cover.jpg',
    'folder.jpg',
    'front.jpg',
    'albumart.jpg',
    'cover.png',
    'folder.png',
  ];
  for (final n in names) {
    try {
      final f = File(p.join(folder, n));
      if (!f.existsSync()) continue;
      final bytes = f.readAsBytesSync(); // lanza si no hay permiso
      if (bytes.isEmpty) continue;
      final mime = n.endsWith('.png') ? 'image/png' : 'image/jpeg';
      return _saveCover(bytes, mime, 'folder|$folder', coversDir);
    } catch (_) {
      continue;
    }
  }
  return null;
}

// Dos FNV-1a de 32 bits (64 bits en total) para evitar colisiones.
String _hash(String s) {
  var a = 0x811c9dc5;
  var b = 0x050c5d1f;
  for (final u in s.codeUnits) {
    a = ((a ^ u) * 0x01000193) & 0xFFFFFFFF;
    b = ((b ^ u) * 0x01000193) & 0xFFFFFFFF;
    b = ((b << 5) ^ (b >> 3)) & 0xFFFFFFFF;
  }
  return a.toRadixString(16).padLeft(8, '0') +
      b.toRadixString(16).padLeft(8, '0');
}

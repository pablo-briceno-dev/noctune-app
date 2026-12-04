import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/core/database/database_providers.dart';
import 'package:noctune/core/theme/theme_providers.dart';
import 'package:noctune/features/library/data/file_system_scanner.dart';
import 'package:noctune/features/library/data/media_permission.dart';
import 'package:noctune/features/library/domain/library_scanner.dart';
import 'package:path/path.dart' as p;

// Carpetas de música ===================================
List<String> defaultMusicFolders() {
  if (Platform.isAndroid) {
    return ['/storage/emulated/0/Music', '/storage/emulated/0/Download'];
  }
  final home =
      Platform.environment['USERPROFILE'] ?? Platform.environment['HOME'];
  return home == null ? [] : [p.join(home, 'Music')];
}

class MusicFoldersNotifier extends Notifier<List<String>> {
  static const _key = 'music_folders';

  @override
  List<String> build() =>
      ref.watch(sharedPrefsProvider).getStringList(_key) ??
      defaultMusicFolders();

  void _save(List<String> v) {
    state = v;
    ref.read(sharedPrefsProvider).setStringList(_key, v);
  }

  void add(String path) {
    if (!state.contains(path)) _save([...state, path]);
  }

  void remove(String path) => _save([...state]..remove(path));
}

final musicFoldersProvider =
    NotifierProvider<MusicFoldersNotifier, List<String>>(
      MusicFoldersNotifier.new,
    );

// Escaneo ==============================
final libraryScannerProvider = Provider<LibraryScanner>(
  (ref) => FileSystemScanner(ref.watch(songsDaoProvider)),
);

enum ScanError { permission, failed }

class ScanState {
  final bool scanning;
  final bool walking;
  final int done;
  final int total;
  final ScanError? error;

  const ScanState({
    this.scanning = false,
    this.walking = false,
    this.done = 0,
    this.total = 0,
    this.error,
  });
}

class ScanController extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  Future<void> scan() async {
    if (state.scanning) return;
    state = const ScanState(scanning: true, walking: true);
    try {
      if (!await ensureMediaPermission()) {
        state = const ScanState(error: ScanError.permission);
        return;
      }
      final excluded = await ref.read(songsDaoProvider).watchExcluded().first;
      await for (final prog
          in ref
              .read(libraryScannerProvider)
              .scan(
                roots: ref.read(musicFoldersProvider),
                excluded: excluded,
              )) {
        state = ScanState(
          scanning: prog.phase != ScanPhase.done,
          walking: prog.phase == ScanPhase.walking,
          done: prog.done,
          total: prog.total,
        );
      }
      state = const ScanState();
    } catch (_) {
      state = const ScanState(error: ScanError.failed);
    }
  }
}

final scanControllerProvider = NotifierProvider<ScanController, ScanState>(
  ScanController.new,
);

// ---------- datos para la UI ----------
final songsProvider = StreamProvider<List<Song>>(
  (ref) => ref.watch(songsDaoProvider).watchAll(),
);
final albumsProvider = StreamProvider<List<AlbumRow>>(
  (ref) => ref.watch(songsDaoProvider).watchAlbums(),
);
final artistsProvider = StreamProvider<List<ArtistRow>>(
  (ref) => ref.watch(songsDaoProvider).watchArtists(),
);
final foldersProvider = StreamProvider<List<FolderRow>>(
  (ref) => ref.watch(songsDaoProvider).watchFolders(),
);

enum SongListKind { album, artist, folder }

class SongListArgs {
  const SongListArgs(this.kind, this.key, this.title);
  final SongListKind kind;
  final String? key; // null = álbum/artista desconocido
  final String title;

  @override
  bool operator ==(Object other) =>
      other is SongListArgs && other.kind == kind && other.key == key;

  @override
  int get hashCode => Object.hash(kind, key);
}

final songListProvider = StreamProvider.family<List<Song>, SongListArgs>((
  ref,
  args,
) {
  final dao = ref.watch(songsDaoProvider);
  return switch (args.kind) {
    SongListKind.album => dao.watchByAlbum(args.key),
    SongListKind.artist => dao.watchByArtist(args.key),
    SongListKind.folder => dao.watchByFolder(args.key ?? ''),
  };
});

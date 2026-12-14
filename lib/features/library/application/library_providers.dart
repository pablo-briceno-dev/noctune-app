import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/core/database/database_providers.dart';
import 'package:noctune/core/theme/theme_providers.dart';
import 'package:noctune/core/utils/stream_utils.dart';
import 'package:noctune/features/library/data/file_system_scanner.dart';
import 'package:noctune/features/library/data/media_permission.dart';
import 'package:noctune/features/library/data/scan_roots.dart';
import 'package:noctune/features/library/domain/library_scanner.dart';
import 'package:path/path.dart' as p;

// ---------- carpetas de música (cuando NO se escanea todo el dispositivo) ----------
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

// ---------- ajustes de escaneo ----------
class ScanSettings {
  final bool scanAll;
  final int minDurationSec; // 0 = sin límite
  final bool ignoreAppFolders;

  const ScanSettings({
    this.scanAll = true,
    this.minDurationSec = 40,
    this.ignoreAppFolders = true,
  });

  ScanSettings copyWith({
    bool? scanAll,
    int? minDurationSec,
    bool? ignoreAppFolders,
  }) => ScanSettings(
    scanAll: scanAll ?? this.scanAll,
    minDurationSec: minDurationSec ?? this.minDurationSec,
    ignoreAppFolders: ignoreAppFolders ?? this.ignoreAppFolders,
  );
}

class ScanSettingsNotifier extends Notifier<ScanSettings> {
  static const _kAll = 'scan_all';
  static const _kMin = 'scan_min_duration_sec';
  static const _kApps = 'scan_ignore_app_folders';

  @override
  ScanSettings build() {
    final prefs = ref.watch(sharedPrefsProvider);
    return ScanSettings(
      scanAll: prefs.getBool(_kAll) ?? true,
      minDurationSec: prefs.getInt(_kMin) ?? 40,
      ignoreAppFolders: prefs.getBool(_kApps) ?? true,
    );
  }

  /// Guarda y vuelve a escanear: la biblioteca refleja el cambio enseguida.
  void _apply(ScanSettings s) {
    state = s;
    final prefs = ref.read(sharedPrefsProvider);
    prefs.setBool(_kAll, s.scanAll);
    prefs.setInt(_kMin, s.minDurationSec);
    prefs.setBool(_kApps, s.ignoreAppFolders);
    ref.read(scanControllerProvider.notifier).scan();
  }

  void setScanAll(bool v) => _apply(state.copyWith(scanAll: v));
  void setMinDuration(int seconds) =>
      _apply(state.copyWith(minDurationSec: seconds));
  void setIgnoreAppFolders(bool v) =>
      _apply(state.copyWith(ignoreAppFolders: v));
}

final scanSettingsProvider =
    NotifierProvider<ScanSettingsNotifier, ScanSettings>(
      ScanSettingsNotifier.new,
    );

final excludedFoldersProvider = StreamProvider<List<String>>(
  (ref) => ref.watch(songsDaoProvider).watchExcluded(),
);

// ---------- escaneo ----------
final libraryScannerProvider = Provider<LibraryScanner>(
  (ref) => FileSystemScanner(ref.watch(songsDaoProvider)),
);

enum ScanError { permission, failed }

/// Súbelo cuando cambie qué se guarda al escanear: fuerza un reescaneo
/// completo una sola vez.
const kScanVersion = 2;
const _kScanVersion = 'scan_version';
const _kLastScan = 'last_scan_ms';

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
  bool _again = false;

  @override
  ScanState build() => const ScanState();

  /// Si se pide un escaneo mientras hay otro en curso, se repite al terminar
  /// para no perder el último cambio de ajustes.
  Future<void> scan({bool full = false}) async {
    if (state.scanning) {
      _again = true;
      return;
    }
    var forceFull = full;
    do {
      _again = false;
      await _scanOnce(full: forceFull);
      forceFull = false;
    } while (_again);
  }

  /// Al abrir la app: solo escanea si pasaron varias horas o la biblioteca
  /// está vacía. Recorrer todo el dispositivo en cada inicio gasta batería.
  Future<void> scanIfStale({Duration maxAge = const Duration(hours: 6)}) async {
    final prefs = ref.read(sharedPrefsProvider);
    final age =
        DateTime.now().millisecondsSinceEpoch - (prefs.getInt(_kLastScan) ?? 0);
    final empty = await ref.read(songsDaoProvider).count() == 0;
    if (empty || age > maxAge.inMilliseconds) await scan();
  }

  Future<void> _scanOnce({required bool full}) async {
    state = const ScanState(scanning: true, walking: true);
    try {
      if (!await ensureMediaPermission()) {
        state = const ScanState(error: ScanError.permission);
        return;
      }
      final prefs = ref.read(sharedPrefsProvider);
      final forceFull =
          full || (prefs.getInt(_kScanVersion) ?? 0) < kScanVersion;
      final settings = ref.read(scanSettingsProvider);
      final roots = settings.scanAll
          ? await deviceRoots()
          : ref.read(musicFoldersProvider);
      final excluded = await ref.read(songsDaoProvider).watchExcluded().first;
      await for (final prog
          in ref
              .read(libraryScannerProvider)
              .scan(
                roots: roots,
                excluded: excluded,
                ignoreAppFolders: settings.ignoreAppFolders,
                minDurationMs: settings.minDurationSec * 1000,
                full: forceFull,
              )) {
        state = ScanState(
          scanning: prog.phase != ScanPhase.done,
          walking: prog.phase == ScanPhase.walking,
          done: prog.done,
          total: prog.total,
        );
      }
      await prefs.setInt(_kScanVersion, kScanVersion);
      await prefs.setInt(_kLastScan, DateTime.now().millisecondsSinceEpoch);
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
// Mientras el escáner guarda lotes, las listas se actualizan como máximo
// cada medio segundo en vez de recalcularse en cada lote.
const _listThrottle = Duration(milliseconds: 500);

final songsProvider = StreamProvider<List<Song>>(
  (ref) =>
      throttleLatest(ref.watch(songsDaoProvider).watchAll(), _listThrottle),
);
final albumsProvider = StreamProvider<List<AlbumRow>>(
  (ref) =>
      throttleLatest(ref.watch(songsDaoProvider).watchAlbums(), _listThrottle),
);
final artistsProvider = StreamProvider<List<ArtistRow>>(
  (ref) =>
      throttleLatest(ref.watch(songsDaoProvider).watchArtists(), _listThrottle),
);
final foldersProvider = StreamProvider<List<FolderRow>>(
  (ref) =>
      throttleLatest(ref.watch(songsDaoProvider).watchFolders(), _listThrottle),
);

enum SongListKind { album, artist, folder, favorites, history }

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
    SongListKind.favorites => ref.watch(favoritesDaoProvider).watchSongs(),
    SongListKind.history =>
      ref.watch(historyDaoProvider).watchRecent(limit: 100),
  };
});

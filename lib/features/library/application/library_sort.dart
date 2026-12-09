import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/theme/theme_providers.dart';
import 'package:noctune/core/utils/text_normalize.dart';
import 'package:noctune/features/library/application/library_providers.dart';

enum SongSortKey { title, artist, album, added, duration }

class LibrarySort {
  final SongSortKey key;
  final bool ascending;

  const LibrarySort({this.key = SongSortKey.title, this.ascending = true});

  LibrarySort copyWith({SongSortKey? key, bool? ascending}) =>
      LibrarySort(key: key ?? this.key, ascending: ascending ?? this.ascending);
}

class LibrarySortNotifier extends Notifier<LibrarySort> {
  static const _kKey = 'library_sort_key';
  static const _kAsc = 'library_sort_asc';

  @override
  LibrarySort build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final i = (prefs.getInt(_kKey) ?? 0).clamp(
      0,
      SongSortKey.values.length - 1,
    );

    return LibrarySort(
      key: SongSortKey.values[i],
      ascending: prefs.getBool(_kAsc) ?? true,
    );
  }

  void _set(LibrarySort s) {
    state = s;
    final prefs = ref.read(sharedPrefsProvider);
    prefs.setInt(_kKey, s.key.index);
    prefs.setBool(_kAsc, s.ascending);
  }

  void setKey(SongSortKey k) => _set(state.copyWith(key: k));
  void setAscending(bool v) => _set(state.copyWith(ascending: v));
}

final librarySortProvider = NotifierProvider<LibrarySortNotifier, LibrarySort>(
  LibrarySortNotifier.new,
);

/// Sección de la barra lateral: una etiqueta y el índice donde empieza
class IndexSection {
  final String label;
  final int start;

  const IndexSection(this.label, this.start);
}

/// "Fecha de añadido": la fecha del archivo (cuándo se copió, descargó o
/// modificó). La fecha en que Noctune lo vio por primera vez sería igual
/// para toda la biblioteca en el primer escaneo
int addedMs(Song s) => s.fileModifiedMs > 0
    ? s.fileModifiedMs
    : s.dateAdded.millisecondsSinceEpoch;

/// Primera letra para la barra lateral: A-Z, '#' (números y símbolos) o
/// [unknown] cuando falta el dato
String firstLetter(String? s, {String unknown = '#'}) {
  final trimmed = s?.trim() ?? '';
  if (trimmed.isEmpty) return unknown;
  final c = normalizeText(trimmed);
  if (c.isEmpty) return unknown;
  final ch = c[0];

  return (ch.compareTo('a') >= 0 && ch.compareTo('z') <= 0)
      ? ch.toUpperCase()
      : '#';
}

String monthLabel(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.month.toString().padLeft(2, '0')}/${(d.year % 100).toString().padLeft(2, '0')}';
}

String songLabel(Song s, SongSortKey key) => switch (key) {
  SongSortKey.title => firstLetter(s.title),
  SongSortKey.artist => firstLetter(s.artist, unknown: '?'),
  SongSortKey.album => firstLetter(s.album, unknown: '?'),
  SongSortKey.added => monthLabel(addedMs(s)),
  SongSortKey.duration =>
    s.durationMs <= 0 ? '-' : '${s.durationMs ~/ 60000} min',
};

List<IndexSection> buildSections(Iterable<String> labels) {
  final out = <IndexSection>[];
  var i = 0;
  String? last;
  for (final l in labels) {
    if (l != last) {
      out.add(IndexSection(l, i));
      last = l;
    }
    i++;
  }
  return out;
}

typedef _Keyed = ({
  Song song,
  String text,
  bool unknown,
  int num,
  String title,
});

/// Ordena sin importar tildes ni mayúsculas. Lo desconocido (sin artista o
/// álbum) queda siempre al final .Dentro de un álbum, las pistas van en orden.
List<Song> sortSongs(List<Song> songs, SongSortKey key, bool ascending) {
  final textBased =
      key == SongSortKey.title ||
      key == SongSortKey.artist ||
      key == SongSortKey.album;

  _Keyed keyed(Song s) {
    final title = normalizeText(s.title);
    switch (key) {
      case SongSortKey.title:
        return (song: s, text: title, unknown: false, num: 0, title: title);
      case SongSortKey.artist:
        final a = s.artist?.trim() ?? '';
        return (
          song: s,
          text: normalizeText(a),
          unknown: a.isEmpty,
          num: 0,
          title: title,
        );
      case SongSortKey.album:
        final a = s.album?.trim() ?? '';
        return (
          song: s,
          text: normalizeText(a),
          unknown: a.isEmpty,
          num: s.trackNumber ?? (1 << 30),
          title: title,
        );
      case SongSortKey.added:
        return (
          song: s,
          text: '',
          unknown: false,
          num: addedMs(s),
          title: title,
        );
      case SongSortKey.duration:
        return (
          song: s,
          text: '',
          unknown: false,
          num: s.durationMs,
          title: title,
        );
    }
  }

  final list = [for (final s in songs) keyed(s)];
  list.sort((a, b) {
    int c;
    if (textBased) {
      if (a.unknown != b.unknown) return a.unknown ? 1 : -1;
      c = a.text.compareTo(b.text);
      if (!ascending) c = -c;
      if (c != 0) return c;
      if (key == SongSortKey.album) {
        final t = a.num.compareTo(b.num);
        if (t != 0) return t;
      }
    } else {
      c = a.num.compareTo(b.num);
      if (!ascending) c = -c;
      if (c != 0) return c;
    }
    final t = a.title.compareTo(b.title);
    return t != 0 ? t : a.song.id.compareTo(b.song.id);
  });

  return [for (final k in list) k.song];
}

/// Orden por nombre para ´álbumes,artistas y carpetas (lo desconocido al final).
List<T> sortByName<T>(
  List<T> items,
  String? Function(T) nameOf,
  bool ascending,
) {
  final list = [
    for (final x in items) (item: x, name: (nameOf(x) ?? '').trim()),
  ];
  list.sort((a, b) {
    final ua = a.name.isEmpty, ub = b.name.isEmpty;
    if (ua != ub) return ua ? 1 : -1;
    final c = normalizeText(a.name).compareTo(normalizeText(b.name));
    return ascending ? c : -c;
  });
  return [for (final k in list) k.item];
}

final sortedSongsProvider = Provider<List<Song>>((ref) {
  final songs = ref.watch(songsProvider).value ?? const <Song>[];
  final sort = ref.watch(librarySortProvider);
  return sortSongs(songs, sort.key, sort.ascending);
});

final songSectionsProvider = Provider<List<IndexSection>>((ref) {
  final songs = ref.watch(sortedSongsProvider);
  final key = ref.watch(librarySortProvider.select((s) => s.key));
  return buildSections(songs.map((s) => songLabel(s, key)));
});
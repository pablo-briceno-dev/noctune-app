import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/features/library/application/library_sort.dart';
import 'package:noctune/l10n/app_localizations.dart';

String sortKeyLabel(AppLocalizations l, SongSortKey k) => switch (k) {
  SongSortKey.title => l.sortByTitle,
  SongSortKey.artist => l.sortByArtist,
  SongSortKey.album => l.sortByAlbum,
  SongSortKey.added => l.sortByAdded,
  SongSortKey.duration => l.sortByDuration,
};

String sortDirLabel(AppLocalizations l, SongSortKey k, bool asc) => switch (k) {
  SongSortKey.added => asc ? l.sortOldest : l.sortNewest,
  SongSortKey.duration => asc ? l.sortShortest : l.sortLongest,
  _ => asc ? l.sortAZ : l.sortZA,
};

/// [songs]: true en la pestaña Canciones (todas las opciones); en las demás
/// solo se elige el sentido A-Z / Z-A.
Future<void> showSortSheet(BuildContext context, {required bool songs}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SortSheet(songs: songs),
    );

class _SortSheet extends ConsumerWidget {
  final bool songs;

  const _SortSheet({required this.songs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final primary = Theme.of(context).colorScheme.primary;
    final sort = ref.watch(librarySortProvider);
    final ctl = ref.read(librarySortProvider.notifier);
    // Fuera de Canciones el orden es siempre por nombre.
    final effectiveKey = songs ? sort.key : SongSortKey.title;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l.sortTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (songs)
              for (final k in SongSortKey.values)
                ListTile(
                  title: Text(sortKeyLabel(l, k)),
                  subtitle: k == SongSortKey.added
                      ? Text(
                          l.sortAddedHint,
                          style: TextStyle(color: t.muted, fontSize: 12),
                        )
                      : null,
                  trailing: sort.key == k
                      ? Icon(Icons.check, color: primary)
                      : null,
                  selected: sort.key == k,
                  onTap: () => ctl.setKey(k),
                ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.arrow_upward),
                      label: Text(sortDirLabel(l, effectiveKey, true)),
                    ),
                    ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.arrow_downward),
                      label: Text(sortDirLabel(l, effectiveKey, false)),
                    ),
                  ],
                  selected: {sort.ascending},
                  onSelectionChanged: (s) => ctl.setAscending(s.first),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

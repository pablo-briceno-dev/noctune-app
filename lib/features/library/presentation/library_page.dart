import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/covert_art.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/library/application/library_sort.dart';
import 'package:noctune/features/library/presentation/song_tile.dart';
import 'package:noctune/features/library/presentation/widgets/index_scroller.dart';
import 'package:noctune/features/library/presentation/widgets/sort_sheet.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scan = ref.watch(scanControllerProvider);
    final tabs = [l.tabSongs, l.tabAlbums, l.tabArtists, l.tabFolders];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.libraryTitle),
        actions: [
          IconButton(
            tooltip: l.sortTitle,
            icon: const Icon(Icons.sort),
            onPressed: () => showSortSheet(context, songs: _tab == 0),
          ),
          IconButton(
            tooltip: l.scanLibrary,
            onPressed: scan.scanning
                ? null
                : () => ref.read(scanControllerProvider.notifier).scan(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: tabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(tabs[i]),
                selected: _tab == i,
                showCheckmark: false,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _tab == i
                      ? Theme.of(context).colorScheme.onPrimary
                      : null,
                ),
                onSelected: (_) => setState(() => _tab = i),
              ),
            ),
          ),
          if (scan.scanning)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinearProgressIndicator(
                    value: !scan.walking && scan.total > 0
                        ? scan.done / scan.total
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    scan.walking || scan.total == 0
                        ? l.scanWalking
                        : l.scanProgress(scan.done, scan.total),
                    style: TextStyle(fontSize: 12, color: context.tokens.muted),
                  ),
                ],
              ),
            ),
          if (scan.error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      scan.error == ScanError.permission
                          ? l.scanPermission
                          : l.scanFailed,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(scanControllerProvider.notifier).scan(),
                    child: Text(l.retry),
                  ),
                  if (scan.error == ScanError.permission)
                    TextButton(
                      onPressed: openAppSettings,
                      child: Text(l.openAppSettings),
                    ),
                ],
              ),
            ),
          Expanded(
            child: switch (_tab) {
              0 => const _SongsTab(),
              1 => const _AlbumsTab(),
              2 => const _ArtistsTab(),
              _ => const _FoldersTab(),
            },
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Center(
    child: Text(text, style: TextStyle(color: context.tokens.muted)),
  );
}

class _SongsTab extends ConsumerWidget {
  const _SongsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(songsProvider);
    if (async.isLoading && !async.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    if (async.hasError && !async.hasValue) {
      return Center(child: Text('${async.error}'));
    }

    final songs = ref.watch(sortedSongsProvider);
    if (songs.isEmpty) return _Empty(l.libraryEmpty);

    final sort = ref.watch(librarySortProvider);
    final sections = ref.watch(songSectionsProvider);
    final service = ref.read(playerServiceProvider);
    final tag = ref.watch(sequenceStateProvider).value?.currentSource?.tag;
    final currentId = tag is MediaItem ? tag.id : null;
    const bigButton = Size.fromHeight(48);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: bigButton),
                  onPressed: () => service.playInOrder(songs),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l.playLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: bigButton),
                  onPressed: () => service.playShuffled(songs),
                  icon: const Icon(Icons.shuffle),
                  label: Text(l.shuffleAll),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 2, 8, 0),
          child: Row(
            children: [
              Text(
                l.songCount(songs.length),
                style: TextStyle(color: context.tokens.muted),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => showSortSheet(context, songs: true),
                    icon: const Icon(Icons.swap_vert, size: 18),
                    label: Text(
                      '${sortKeyLabel(l, sort.key)} · ${sortDirLabel(l, sort.key, sort.ascending)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedScrollList(
            // Al cambiar el orden la lista vuelve al principio.
            key: ValueKey('${sort.key.name}-${sort.ascending}'),
            itemCount: songs.length,
            itemExtent: 72,
            sections: sections,
            itemBuilder: (_, i) => SongTile(
              song: songs[i],
              current: songs[i].id.toString() == currentId,
              onTap: () => service.loadSongs(songs, startIndex: i),
            ),
          ),
        ),
      ],
    );
  }
}

class _AlbumsTab extends ConsumerWidget {
  const _AlbumsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final asc = ref.watch(librarySortProvider.select((s) => s.ascending));
    return ref
        .watch(albumsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (raw) {
            if (raw.isEmpty) return _Empty(l.libraryEmpty);
            final list = sortByName(raw, (a) => a.title, asc);
            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.78,
              ),
              itemCount: list.length,
              itemBuilder: (_, i) {
                final a = list[i];
                final title = a.title ?? l.unknownAlbum;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => context.push(
                    AppRoutes.toLibraryDetail(),
                    extra: SongListArgs(SongListKind.album, a.title, title),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: CoverArt(path: a.artworkPath, radius: 20),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        a.artist ?? l.songCount(a.songCount),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.tokens.muted,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
  }
}

class _ArtistsTab extends ConsumerWidget {
  const _ArtistsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final asc = ref.watch(librarySortProvider.select((s) => s.ascending));
    return ref
        .watch(artistsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (raw) {
            if (raw.isEmpty) return _Empty(l.libraryEmpty);
            final list = sortByName(raw, (a) => a.name, asc);
            final sections = buildSections(
              list.map((a) => firstLetter(a.name, unknown: '?')),
            );
            return IndexedScrollList(
              key: ValueKey('artists-$asc'),
              itemCount: list.length,
              itemExtent: 72,
              sections: sections,
              itemBuilder: (_, i) {
                final a = list[i];
                final name = a.name ?? l.unknownArtist;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: t.surface2,
                    child: Text(name.characters.first.toUpperCase()),
                  ),
                  title: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    l.songCount(a.songCount),
                    style: TextStyle(color: t.muted),
                  ),
                  onTap: () => context.push(
                    AppRoutes.toLibraryDetail(),
                    extra: SongListArgs(SongListKind.artist, a.name, name),
                  ),
                );
              },
            );
          },
        );
  }
}

class _FoldersTab extends ConsumerWidget {
  const _FoldersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final asc = ref.watch(librarySortProvider.select((s) => s.ascending));
    return ref
        .watch(foldersProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (raw) {
            if (raw.isEmpty) return _Empty(l.libraryEmpty);
            final list = sortByName(raw, (f) => p.basename(f.path), asc);
            final sections = buildSections(
              list.map((f) => firstLetter(p.basename(f.path))),
            );
            return IndexedScrollList(
              key: ValueKey('folders-$asc'),
              itemCount: list.length,
              itemExtent: 72,
              sections: sections,
              itemBuilder: (_, i) {
                final f = list[i];
                return ListTile(
                  leading: Icon(Icons.folder_outlined, color: t.muted),
                  title: Text(
                    p.basename(f.path),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    f.path,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: t.muted),
                  ),
                  trailing: Text(
                    '${f.songCount}',
                    style: TextStyle(color: t.muted),
                  ),
                  onTap: () => context.push(
                    AppRoutes.toLibraryDetail(),
                    extra: SongListArgs(
                      SongListKind.folder,
                      f.path,
                      p.basename(f.path),
                    ),
                  ),
                );
              },
            );
          },
        );
  }
}

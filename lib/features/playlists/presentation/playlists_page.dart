import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/database_providers.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/covert_art.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/playlists/application/playlists_providers.dart';
import 'package:noctune/features/playlists/presentation/playlist_dialogs.dart';

class PlaylistsPage extends ConsumerWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final playlists = ref.watch(playlistsProvider).value ?? const <Playlist>[];
    final favCount = ref.watch(favoriteIdsProvider).value?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.playlistsTitle),
        actions: [
          IconButton(
            tooltip: l.newPlaylist,
            icon: const Icon(Icons.add),
            onPressed: () async {
              final name = await promptPlaylistName(context);
              if (name != null && name.isNotEmpty) {
                await ref.read(playlistsDaoProvider).create(name);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Material(
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [t.accent, Color.lerp(t.accent, t.surface2, 0.7)!],
                ),
              ),
              child: InkWell(
                onTap: () => context.push(
                  AppRoutes.toListsDetail(),
                  extra: SongListArgs(
                    SongListKind.favorites,
                    null,
                    l.favoritesTitle,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 24,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.favorite, color: Colors.white, size: 32),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.favoritesTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            l.songCount(favCount),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (playlists.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Center(
                child: Text(l.noPlaylists, style: TextStyle(color: t.muted)),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.8,
              ),
              itemCount: playlists.length,
              itemBuilder: (context, index) =>
                  _PlaylistCard(playlist: playlists[index]),
            ),
        ],
      ),
    );
  }
}

class _PlaylistCard extends ConsumerWidget {
  final Playlist playlist;

  const _PlaylistCard({required this.playlist});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final songs =
        ref.watch(playlistSongsProvider(playlist.id)).value ?? const <Song>[];

    Widget cell(int i) {
      final art = i < songs.length ? songs[i].artworkPath : null;
      return Expanded(
        child: art == null
            ? Container(color: t.surface2)
            : SizedBox.expand(child: CoverArt(path: art, radius: 0)),
      );
    }

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => context.push(AppRoutes.toListsPlaylist(playlist.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  Expanded(child: Row(children: [cell(0), cell(1)])),
                  Expanded(child: Row(children: [cell(2), cell(3)])),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            playlist.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          Text(
            context.l10n.songCount(songs.length),
            style: TextStyle(fontSize: 12, color: t.muted),
          ),
        ],
      ),
    );
  }
}

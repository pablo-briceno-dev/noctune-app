import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/database/database_providers.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/features/library/presentation/song_tile.dart';
import 'package:noctune/features/playlists/application/playlists_providers.dart';
import 'package:noctune/features/playlists/presentation/playlist_dialogs.dart';

class PlaylistDetailPage extends ConsumerWidget {
  final int id;

  const PlaylistDetailPage({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final dao = ref.read(playlistsDaoProvider);
    final service = ref.read(playerServiceProvider);
    final name = ref
        .watch(playlistsProvider)
        .value
        ?.where((p) => p.id == id)
        .firstOrNull
        ?.name;
    final entries = ref.watch(playlistEntriesProvider(id)).value ?? const [];
    final tag = ref.watch(sequenceStateProvider).value?.currentSource?.tag;
    final currentId = tag is MediaItem ? tag.id : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: l.playAll,
            onPressed: entries.isEmpty
                ? null
                : () => service.loadSongs([for (final e in entries) e.song]),
            icon: const Icon(Icons.play_arrow),
          ),
          PopupMenuButton<String>(
            tooltip: l.more,
            onSelected: (v) async {
              if (v == 'rename') {
                final n = await promptPlaylistName(context, initial: name);
                if (n != null && n.isNotEmpty) await dao.rename(id, n);
              } else if (v == 'delete') {
                if (await confirmDeletePlaylist(context)) {
                  await dao.remove(id);
                  if (context.mounted) context.pop();
                }
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'rename', child: Text(l.rename)),
              PopupMenuItem(value: 'delete', child: Text(l.delete)),
            ],
          ),
        ],
      ),
      body: entries.isEmpty
          ? Center(
              child: Text(
                l.emptyPlaylist,
                style: TextStyle(color: context.tokens.muted),
              ),
            )
          : ReorderableListView.builder(
              itemBuilder: (_, i) {
                final e = entries[i];
                return SongTile(
                  key: ValueKey(e.entry.id),
                  song: e.song,
                  current: e.song.id.toString() == currentId,
                  onTap: () => service.loadSongs([
                    for (final x in entries) x.song,
                  ], startIndex: i),
                  onRemove: () => dao.removeEntry(e.entry.id),
                );
              },
              itemCount: entries.length,
              onReorderItem: (oldIndex, newIndex) {
                if (newIndex > oldIndex) newIndex -= 1;
                final ids = [for (final e in entries) e.entry.id];
                ids.insert(newIndex, ids.removeAt(oldIndex));
                dao.reorder(id, ids);
              },
            ),
    );
  }
}

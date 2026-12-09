import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/library/presentation/song_tile.dart';

class SongListPage extends ConsumerWidget {
  const SongListPage({super.key, required this.args});
  final SongListArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final songs = ref.watch(songListProvider(args)).value ?? const <Song>[];
    final tag = ref.watch(sequenceStateProvider).value?.currentSource?.tag;
    final currentId = tag is MediaItem ? tag.id : null;
    final service = ref.read(playerServiceProvider);
    final empty = switch (args.kind) {
      SongListKind.favorites => l.emptyFavorites,
      SongListKind.history => l.emptyHistory,
      _ => l.comingSoon,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(args.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: l.playAll,
            onPressed: songs.isEmpty ? null : () => service.playInOrder(songs),
            icon: const Icon(Icons.play_arrow),
          ),
          IconButton(
            tooltip: l.shuffleAll,
            onPressed: songs.isEmpty ? null : () => service.playShuffled(songs),
            icon: const Icon(Icons.shuffle),
          ),
        ],
      ),
      body: songs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  empty,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.tokens.muted),
                ),
              ),
            )
          : ListView.builder(
              itemCount: songs.length,
              itemExtent: 72,
              itemBuilder: (_, i) => SongTile(
                song: songs[i],
                current: songs[i].id.toString() == currentId,
                onTap: () => service.loadSongs(songs, startIndex: i),
              ),
            ),
    );
  }
}

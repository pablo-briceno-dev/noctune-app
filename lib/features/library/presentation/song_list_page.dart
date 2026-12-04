import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/library/presentation/song_tile.dart';

class SongListPage extends ConsumerWidget {
  final SongListArgs args;
  
  const SongListPage({super.key, required this.args});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(songListProvider(args));
    final songs = async.value ?? const <Song>[];
    final tag = ref.watch(sequenceStateProvider).value?.currentSource?.tag;
    final currentId = tag is MediaItem ? tag.id : null;
    final service = ref.read(playerServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(args.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: context.l10n.playAll,
            onPressed: songs.isEmpty ? null : () => service.loadSongs(songs),
            icon: const Icon(Icons.play_arrow),
          ),
        ],
      ),
      body: ListView.builder(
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

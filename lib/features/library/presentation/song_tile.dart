import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/database_providers.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/covert_art.dart';
import 'package:noctune/features/playlists/application/playlists_providers.dart';
import 'package:noctune/features/playlists/presentation/playlist_dialogs.dart';

String _fmt(int ms) {
  if (ms <= 0) return '';
  final d = Duration(milliseconds: ms);
  return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}

class SongTile extends ConsumerWidget {
  final Song song;
  final bool current;
  final VoidCallback onTap;

  /// Si se pasa, el menú ofrece "Quitar de esta lista".
  final VoidCallback? onRemove;
  
  const SongTile({
    super.key,
    required this.song,
    required this.current,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final primary = Theme.of(context).colorScheme.primary;
    final muted = context.tokens.muted;
    final isFav = ref.watch(
      favoriteIdsProvider.select((a) => a.value?.contains(song.id) ?? false),
    );

    return ListTile(
      onTap: onTap,
      leading: CoverArt(path: song.artworkPath, size: 48, radius: 10),
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: current ? primary : null,
        ),
      ),
      subtitle: Text(
        song.artist ?? l.unknownArtist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: muted),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isFav)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(Icons.favorite, size: 16, color: primary),
            ),
          current
              ? Icon(Icons.graphic_eq, color: primary)
              : Text(
                  _fmt(song.durationMs),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
          PopupMenuButton<String>(
            tooltip: l.more,
            onSelected: (v) async {
              switch (v) {
                case 'fav':
                  await ref.read(favoritesDaoProvider).toggle(song.id);
                case 'playlist':
                  await showAddToPlaylistSheet(context, ref, [song.id]);
                case 'remove':
                  onRemove?.call();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'fav',
                child: Text(isFav ? l.removeFromFavorites : l.addToFavorites),
              ),
              PopupMenuItem(value: 'playlist', child: Text(l.addToPlaylist)),
              if (onRemove != null)
                PopupMenuItem(
                  value: 'remove',
                  child: Text(l.removeFromPlaylist),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

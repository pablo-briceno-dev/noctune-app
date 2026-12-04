import 'package:flutter/material.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/covert_art.dart';

String _fmt(int ms) {
  if (ms <= 0) return '';
  final d = Duration(milliseconds: ms);
  return '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}

class SongTile extends StatelessWidget {
  final Song song;
  final bool current;
  final VoidCallback onTap;

  const SongTile({
    super.key,
    required this.song,
    required this.current,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final muted = context.tokens.muted;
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
        song.artist ?? context.l10n.unknownArtist,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: muted),
      ),
      trailing: current
          ? Icon(Icons.graphic_eq, color: primary)
          : Text(
              _fmt(song.durationMs),
              style: TextStyle(fontSize: 12, color: muted),
            ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/covert_art.dart';
import 'package:noctune/features/home/application/home_providers.dart';
import 'package:noctune/features/library/application/library_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final recent = ref.watch(recentSongsProvider).value ?? const <Song>[];

    Widget quick(IconData icon, String label, SongListKind kind) => Expanded(
      child: Material(
        color: t.surface2,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(
            AppRoutes.toHomeDetail(),
            extra: SongListArgs(kind, null, label),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l.homeTitle),
        actions: [
          IconButton(
            tooltip: l.settingsTooltip,
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              quick(Icons.favorite, l.favoritesTitle, SongListKind.favorites),
              const SizedBox(width: 12),
              quick(Icons.history, l.historyTitle, SongListKind.history),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 28, bottom: 12),
            child: Text(
              l.recentlyPlayed,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
          ),
          if (recent.isEmpty)
            Text(l.emptyHistory, style: TextStyle(color: t.muted))
          else
            SizedBox(
              height: 176,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: recent.length,
                separatorBuilder: (_, _) => const SizedBox(width: 24),
                itemBuilder: (_, i) {
                  final s = recent[i];
                  return InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => ref
                        .read(playerServiceProvider)
                        .loadSongs(recent, startIndex: i),
                    child: SizedBox(
                      width: 120,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CoverArt(path: s.artworkPath, size: 120, radius: 18),
                          const SizedBox(height: 8),
                          Text(
                            s.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            s.artist ?? l.unknownArtist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, color: t.muted),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

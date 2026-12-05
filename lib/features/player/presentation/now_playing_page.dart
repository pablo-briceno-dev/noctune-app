import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/audio/visualizer_provider.dart';
import 'package:noctune/core/database/database_providers.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/covert_art.dart';
import 'package:noctune/features/player/presentation/queue_sheet.dart';
import 'package:noctune/features/player/presentation/reactive_cover.dart';
import 'package:noctune/features/playlists/application/playlists_providers.dart';

String _fmt(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

class NowPlayingPage extends ConsumerWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final service = ref.watch(playerServiceProvider);
    final p = service.player;
    final tag = ref.watch(sequenceStateProvider).value?.currentSource?.tag;
    final title = tag is MediaItem ? tag.title : l.nothingPlaying;
    final artist = tag is MediaItem ? (tag.artist ?? l.unknownArtist) : '';
    final art = tag is MediaItem ? tag.artUri?.toFilePath() : null;
    final int? songId = tag is MediaItem ? int.tryParse(tag.id) : null;
    final isFav =
        songId != null &&
        ref.watch(
          favoriteIdsProvider.select((a) => a.value?.contains(songId) ?? false),
        );
    final playing = ref.watch(playingProvider).value ?? false;
    final pos = ref.watch(positionProvider).value ?? Duration.zero;
    final dur = ref.watch(durationProvider).value ?? Duration.zero;
    final shuffle = ref.watch(shuffleProvider).value ?? false;
    final loop = ref.watch(loopModeProvider).value ?? LoopMode.off;
    final reactive = Platform.isAndroid && ref.watch(visualizerEnabledProvider);
    final t = context.tokens;
    final primary = Theme.of(context).colorScheme.primary;
    final maxMs = dur.inMilliseconds;

    final cover = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: t.accent.withValues(alpha: 0.25),
            blurRadius: 50,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: CoverArt(path: art, radius: 28),
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: l.minimize,
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.keyboard_arrow_down, size: 32),
                  ),
                  Text(
                    l.nowPlayingLabel,
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.2,
                      color: t.muted,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: reactive
                        ? ReactiveCover(radius: 28, child: cover)
                        : cover,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 16, color: t.muted),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isFav ? l.removeFromFavorites : l.addToFavorites,
                    onPressed: songId == null
                        ? null
                        : () => ref.read(favoritesDaoProvider).toggle(songId),
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? primary : t.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Slider(
                value: maxMs > 0
                    ? pos.inMilliseconds.clamp(0, maxMs).toDouble()
                    : 0,
                max: maxMs > 0 ? maxMs.toDouble() : 1,
                onChanged: maxMs > 0
                    ? (v) => p.seek(Duration(milliseconds: v.round()))
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _fmt(pos),
                      style: TextStyle(fontSize: 12, color: t.muted),
                    ),
                    Text(
                      _fmt(dur),
                      style: TextStyle(fontSize: 12, color: t.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: l.shuffle,
                    onPressed: service.toggleShuffle,
                    icon: Icon(
                      Icons.shuffle,
                      color: shuffle ? primary : t.muted,
                    ),
                  ),
                  IconButton(
                    tooltip: l.previous,
                    iconSize: 36,
                    onPressed: p.seekToPrevious,
                    icon: const Icon(Icons.skip_previous),
                  ),
                  IconButton.filled(
                    tooltip: playing ? l.pause : l.play,
                    iconSize: 40,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(72, 72),
                    ),
                    onPressed: playing ? p.pause : p.play,
                    icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  ),
                  IconButton(
                    tooltip: l.next,
                    iconSize: 36,
                    onPressed: p.seekToNext,
                    icon: const Icon(Icons.skip_next),
                  ),
                  IconButton(
                    tooltip: l.repeat,
                    onPressed: service.cycleRepeat,
                    icon: Icon(
                      loop == LoopMode.one ? Icons.repeat_one : Icons.repeat,
                      color: loop == LoopMode.off ? t.muted : primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => showQueueSheet(context),
                    icon: const Icon(Icons.queue_music),
                    label: Text(l.queueTitle),
                  ),
                  if (Platform.isAndroid) ...[
                    const SizedBox(width: 8),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () => context.push(AppRoutes.equalizer),
                      icon: const Icon(Icons.equalizer),
                      label: Text(l.equalizerTitle),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

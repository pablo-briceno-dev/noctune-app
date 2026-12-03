import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/art_placeholder.dart';

String _fmt(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

class NowPlayingPage extends ConsumerWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(playerServiceProvider);
    final p = service.player;
    final tag = ref.watch(sequenceStateProvider).value?.currentSource?.tag;
    final title = tag is MediaItem ? tag.title : 'Nada en reproducción';
    final artist = tag is MediaItem ? (tag.artist ?? '') : '';
    final playing = ref.watch(playingProvider).value ?? false;
    final pos = ref.watch(positionProvider).value ?? Duration.zero;
    final dur = ref.watch(durationProvider).value ?? Duration.zero;
    final shuffle = ref.watch(shuffleProvider).value ?? false;
    final loop = ref.watch(loopModeProvider).value ?? LoopMode.off;
    final t = context.tokens;
    final primary = Theme.of(context).colorScheme.primary;
    final max = dur.inMilliseconds.toDouble();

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
                    tooltip: 'Minimizar',
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.keyboard_arrow_down, size: 32),
                  ),
                  Text(
                    'REPRODUCIENDO',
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
                    child: DecoratedBox(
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
                      child: const ArtPlaceholder(radius: 28),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  artist,
                  style: TextStyle(fontSize: 16, color: t.muted),
                ),
              ),
              const SizedBox(height: 12),
              Slider(
                value: max > 0
                    ? pos.inMilliseconds.clamp(0, max.toInt()).toDouble()
                    : 0,
                max: max > 0 ? max : 1,
                onChanged: max > 0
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
                    tooltip: 'Aleatorio',
                    onPressed: service.toggleShuffle,
                    icon: Icon(
                      Icons.shuffle,
                      color: shuffle ? primary : t.muted,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Anterior',
                    iconSize: 36,
                    onPressed: p.seekToPrevious,
                    icon: const Icon(Icons.skip_previous),
                  ),
                  IconButton.filled(
                    tooltip: playing ? 'Pausar' : 'Reproducir',
                    iconSize: 40,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(72, 72),
                    ),
                    onPressed: playing ? p.pause : p.play,
                    icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                  ),
                  IconButton(
                    tooltip: 'Siguiente',
                    iconSize: 36,
                    onPressed: p.seekToNext,
                    icon: const Icon(Icons.skip_next),
                  ),
                  IconButton(
                    tooltip: 'Repetir',
                    onPressed: service.cycleRepeat,
                    icon: Icon(
                      loop == LoopMode.one ? Icons.repeat_one : Icons.repeat,
                      color: loop == LoopMode.off ? t.muted : primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

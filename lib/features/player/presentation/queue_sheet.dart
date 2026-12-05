import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/covert_art.dart';

Future<void> showQueueSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) =>
      const FractionallySizedBox(heightFactor: 0.75, child: _QueueSheet()),
);

class _QueueSheet extends ConsumerWidget {
  const _QueueSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final primary = Theme.of(context).colorScheme.primary;
    final p = ref.watch(playerServiceProvider).player;
    final seq = ref.watch(sequenceStateProvider).value;
    final shuffled = ref.watch(shuffleProvider).value ?? false;

    if (seq == null || seq.sequence.isEmpty) {
      return Center(
        child: Text(l.queueEmpty, style: TextStyle(color: t.muted)),
      );
    }

    final items = shuffled ? seq.effectiveSequence : seq.sequence;
    final current = seq.currentSource;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(
            children: [
              Text(
                l.queueTitle,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(l.songCount(items.length), style: TextStyle(color: t.muted)),
            ],
          ),
        ),
        if (shuffled)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.queueShuffleNote,
                style: TextStyle(fontSize: 12, color: t.muted),
              ),
            ),
          ),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: items.length,
            onReorderItem: (oldIndex, newIndex) {
              if (shuffled) return;
              if (newIndex > oldIndex) newIndex -= 1;
              p.moveAudioSource(oldIndex, newIndex);
            },
            itemBuilder: (_, i) {
              final src = items[i];
              final tag = src.tag;
              final original = shuffled ? seq.sequence.indexOf(src) : i;
              final isCurrent = src == current;

              return ListTile(
                key: ObjectKey(src),
                leading: CoverArt(
                  path: tag is MediaItem ? tag.artUri?.toFilePath() : null,
                  size: 44,
                  radius: 10,
                ),
                title: Text(
                  tag is MediaItem ? tag.title : '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isCurrent ? primary : null,
                  ),
                ),
                subtitle: Text(
                  tag is MediaItem ? (tag.artist ?? l.unknownArtist) : '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: t.muted),
                ),
                onTap: () async {
                  await p.seek(Duration.zero, index: original);
                  p.play();
                },
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isCurrent) Icon(Icons.graphic_eq, color: primary),
                    IconButton(
                      tooltip: l.removeFromQueue,
                      icon: const Icon(Icons.close),
                      onPressed: () => p.removeAudioSourceAt(original),
                    ),
                    if (!shuffled)
                      ReorderableDragStartListener(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Icon(Icons.drag_handle, color: t.muted),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

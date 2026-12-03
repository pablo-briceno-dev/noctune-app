import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/audio/player_service.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/art_placeholder.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key});

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> {
  static const _tabs = ['Canciones', 'Albumes', 'Artistas', 'Carpetas'];
  int _tab = 0;

  //? Temporal
  Future<void> _pick() async {
    final res = await FilePicker.pickFiles(
      type: FileType.audio,
      // allowMultiple: true,
    );
    final tracks = [
      for (final f in res)
        if (f.path != null)
          Track(f.path!, f.name.replaceFirst(RegExp(r'\.[^.]+$'), '')),
    ];
    if (tracks.isNotEmpty) {
      await ref.read(playerServiceProvider).loadQueue(tracks);
    }
  }

  @override
  Widget build(BuildContext context) {
    final seq = ref.watch(sequenceStateProvider).value;
    final queue = seq?.sequence ?? const [];
    final primary = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Biblioteca'),
        actions: [
          IconButton(
            tooltip: 'Añadir música',
            onPressed: _pick,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _tabs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(_tabs[i]),
                selected: _tab == i,
                showCheckmark: false,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _tab == i
                      ? Theme.of(context).colorScheme.onPrimary
                      : null,
                ),
                onSelected: (_) => setState(() => _tab = i),
              ),
            ),
          ),
          Expanded(
            child: _tab != 0 || queue.isEmpty
                ? Center(
                    child: Text(
                      _tab != 0
                          ? 'Próximamente'
                          : 'Toca + para añadir canciones',
                      style: TextStyle(color: context.tokens.muted),
                    ),
                  )
                : ListView.builder(
                    itemCount: queue.length,
                    itemBuilder: (_, i) {
                      final tag = queue[i].tag;
                      final current = i == seq?.currentIndex;
                      return ListTile(
                        leading: const ArtPlaceholder(size: 48, radius: 10),
                        title: Text(
                          tag is MediaItem ? tag.title : 'Pista ${i + 1}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: current ? primary : null,
                          ),
                        ),
                        subtitle: Text(
                          tag is MediaItem ? (tag.artist ?? '') : '',
                          style: TextStyle(color: context.tokens.muted),
                        ),
                        trailing: current
                            ? Icon(Icons.graphic_eq, color: primary)
                            : null,
                        onTap: () => ref
                            .read(playerServiceProvider)
                            .player
                            .seek(Duration.zero, index: i),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

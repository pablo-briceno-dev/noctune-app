import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/audio/player_service.dart';
import 'package:noctune/main.dart';
import 'package:permission_handler/permission_handler.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = PlayerService();

  @override
  void initState() {
    super.initState();
    // Android 13+: sin este permiso no aparece la notificación multimedia.
    Permission.notification.request();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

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
    if (tracks.isNotEmpty) await _service.loadQueue(tracks);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Noctune',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Añadir música',
            onPressed: _pick,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: StreamBuilder<SequenceState?>(
        stream: _service.player.sequenceStateStream,
        builder: (context, snap) {
          final state = snap.data;
          final queue = state?.sequence ?? const [];
          if (queue.isEmpty) {
            return const Center(child: Text('Toca + para añadir canciones'));
          }
          return ListView.builder(
            itemCount: queue.length,
            itemBuilder: (_, i) {
              final tag = queue[i].tag;
              final current = i == state?.currentIndex;
              return ListTile(
                title: Text(
                  tag is MediaItem ? tag.title : 'Pista ${i + 1}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: current ? NoctuneApp.coral : null,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                trailing: current
                    ? const Icon(Icons.graphic_eq, color: NoctuneApp.coral)
                    : null,
                onTap: () => _service.player.seek(Duration.zero, index: i),
              );
            },
          );
        },
      ),
      bottomNavigationBar: _MiniPlayer(_service),
    );
  }
}

class _MiniPlayer extends StatelessWidget {
  const _MiniPlayer(this.service);
  final PlayerService service;

  @override
  Widget build(BuildContext context) {
    final p = service.player;
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        decoration: BoxDecoration(
          color: const Color(0xFF23244A),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StreamBuilder<SequenceState?>(
              stream: p.sequenceStateStream,
              builder: (_, s) {
                final tag = s.data?.currentSource?.tag;
                return Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tag is MediaItem ? tag.title : 'Nada en reproducción',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StreamBuilder<bool>(
                  stream: p.shuffleModeEnabledStream,
                  builder: (_, s) => IconButton(
                    tooltip: 'Aleatorio',
                    onPressed: service.toggleShuffle,
                    icon: Icon(
                      Icons.shuffle,
                      color: (s.data ?? false) ? NoctuneApp.coral : null,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Anterior',
                  onPressed: p.seekToPrevious,
                  icon: const Icon(Icons.skip_previous),
                ),
                StreamBuilder<PlayerState>(
                  stream: p.playerStateStream,
                  builder: (_, s) {
                    final playing = s.data?.playing ?? false;
                    return IconButton.filled(
                      tooltip: playing ? 'Pausar' : 'Reproducir',
                      onPressed: playing ? p.pause : p.play,
                      icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'Siguiente',
                  onPressed: p.seekToNext,
                  icon: const Icon(Icons.skip_next),
                ),
                StreamBuilder<LoopMode>(
                  stream: p.loopModeStream,
                  builder: (_, s) {
                    final mode = s.data ?? LoopMode.off;
                    return IconButton(
                      tooltip: 'Repetir',
                      onPressed: service.cycleRepeat,
                      icon: Icon(
                        mode == LoopMode.one ? Icons.repeat_one : Icons.repeat,
                        color: mode == LoopMode.off ? null : NoctuneApp.coral,
                      ),
                    );
                  },
                ),
              ],
            ),
            StreamBuilder<Duration>(
              stream: p.positionStream,
              builder: (_, s) {
                final max = (p.duration ?? Duration.zero).inMilliseconds;
                final pos = (s.data ?? Duration.zero).inMilliseconds;
                return Slider(
                  value: max > 0 ? pos.clamp(0, max).toDouble() : 0,
                  max: max > 0 ? max.toDouble() : 1,
                  onChanged: max > 0
                      ? (v) => p.seek(Duration(milliseconds: v.round()))
                      : null,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

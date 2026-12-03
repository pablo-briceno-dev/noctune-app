import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

class Track {
  const Track(this.path, this.title);
  final String path;
  final String title;
}

/// Envuelve just_audio. La UI solo habla con esta clase, así el motor
/// se puede reemplazar o extender (escritorio) sin tocar las pantallas.
class PlayerService {
  final AudioPlayer player = AudioPlayer();

  Future<void> loadQueue(List<Track> tracks, {int startIndex = 0}) async {
    final sources = [
      for (final t in tracks)
        AudioSource.uri(
          Uri.file(t.path),
          tag: MediaItem(
            id: t.path,
            title: t.title,
            artist: 'Artista desconocido',
          ),
        ),
    ];
    await player.setAudioSources(sources, initialIndex: startIndex);
    await player.play();
  }

  Future<void> toggleShuffle() async {
    final enable = !player.shuffleModeEnabled;
    if (enable) await player.shuffle();
    await player.setShuffleModeEnabled(enable);
  }

  Future<void> cycleRepeat() {
    return player.setLoopMode(switch (player.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    });
  }

  Future<void> dispose() => player.dispose();
}

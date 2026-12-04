import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/database/app_database.dart';

/// Envuelve just_audio. La UI nunca usa AudioPlayer directamente.
class PlayerService {
  final AudioPlayer player = AudioPlayer();

  Future<void> loadSongs(List<Song> songs, {int startIndex = 0}) async {
    final sources = [
      for (final s in songs)
        AudioSource.uri(
          Uri.file(s.path),
          tag: MediaItem(
            id: s.id.toString(),
            title: s.title,
            artist: s.artist,
            album: s.album,
            duration: s.durationMs > 0
                ? Duration(milliseconds: s.durationMs)
                : null,
            artUri: s.artworkPath == null ? null : Uri.file(s.artworkPath!),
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

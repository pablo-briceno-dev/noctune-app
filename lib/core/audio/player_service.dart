import 'dart:io';
import 'dart:math';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/database/app_database.dart';

/// Envuelve just_audio. La UI nunca usa AudioPlayer directamente.
class PlayerService {
  PlayerService() : equalizer = Platform.isAndroid ? AndroidEqualizer() : null {
    // El ecualizador debe declararse al crear el reproductor.
    player = AudioPlayer(
      audioPipeline: equalizer == null
          ? null
          : AudioPipeline(androidAudioEffects: [equalizer!]),
    );
  }

  /// Solo existe en Android.
  final AndroidEqualizer? equalizer;
  late final AudioPlayer player;

  /// Solo se pasa la carátula si el archivo se puede abrir; si no, el servicio
  /// de audio de Android falla al decodificarla.
  Uri? _artUri(String? path, Map<String, bool> memo) {
    if (path == null) return null;
    final ok = memo.putIfAbsent(path, () {
      try {
        File(path).openSync().closeSync();
        return true;
      } catch (_) {
        return false;
      }
    });
    return ok ? Uri.file(path) : null;
  }

  List<AudioSource> _sources(List<Song> songs) {
    final memo = <String, bool>{};
    return [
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
            artUri: _artUri(s.artworkPath, memo),
          ),
        ),
    ];
  }

  Future<void> loadSongs(List<Song> songs, {int startIndex = 0}) async {
    await player.setAudioSources(_sources(songs), initialIndex: startIndex);
    await player.play();
  }

  /// Reproduce en el orden dado y apaga el modo aleatorio.
  Future<void> playInOrder(List<Song> songs, {int startIndex = 0}) async {
    if (songs.isEmpty) return;
    await player.setShuffleModeEnabled(false);
    await loadSongs(songs, startIndex: startIndex);
  }

  /// Mezcla toda la lista, empieza por una canción al azar y deja el modo
  /// aleatorio activado.
  Future<void> playShuffled(List<Song> songs) async {
    if (songs.isEmpty) return;
    await player.setAudioSources(
      _sources(songs),
      initialIndex: Random().nextInt(songs.length),
    );
    await player.shuffle();
    await player.setShuffleModeEnabled(true);
    await player.play();
  }

  /// Añade a la cola: justo después de la canción actual ([next]) o al final.
  /// Con la cola vacía, empieza a reproducir.
  Future<void> enqueue(List<Song> songs, {required bool next}) async {
    if (player.audioSources.isEmpty) {
      await loadSongs(songs);
      return;
    }
    final sources = _sources(songs);
    if (next) {
      await player.insertAudioSources((player.currentIndex ?? -1) + 1, sources);
    } else {
      await player.addAudioSources(sources);
    }
  }

  /// Recupera la cola guardada sin empezar a sonar.
  Future<void> restore(
    List<Song> songs, {
    required int index,
    required Duration position,
    required bool shuffle,
    required LoopMode loopMode,
  }) async {
    await player.setAudioSources(
      _sources(songs),
      initialIndex: index,
      initialPosition: position,
    );
    await player.setLoopMode(loopMode);
    if (shuffle) {
      await player.shuffle();
      await player.setShuffleModeEnabled(true);
    }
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

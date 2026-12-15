import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/audio/player_service.dart';
import 'package:noctune/core/database/daos/history_dao.dart';
import 'package:noctune/core/database/daos/queue_dao.dart';
import 'package:noctune/core/database/database_providers.dart';

/// Guarda la cola y la posición, registra el historial y recupera todo al abrir
class PlaybackPersistence {
  final PlayerService _service;
  final QueueDao _queue;
  final HistoryDao _history;

  PlaybackPersistence(this._service, this._queue, this._history);

  final _subs = <StreamSubscription<dynamic>>[];
  Timer? _debounce;
  Timer? _periodic;
  List<int> _savedIds = const [];
  String? _currentId;
  bool _recorded = false;

  AudioPlayer get _p => _service.player;

  /// Debe llamarse ANTES de start(), para no pisar la cola guardada con una vacía.
  Future<void> restore() async {
    try {
      final songs = await _queue.loadQueue();
      if (songs.isEmpty) return;
      final st = await _queue.loadState();
      await _service.restore(
        songs,
        index: (st?.currentIndex ?? 0).clamp(0, songs.length - 1),
        position: Duration(milliseconds: st?.positionMs ?? 0),
        shuffle: st?.shuffle ?? false,
        loopMode: LoopMode.values[(st?.loopMode ?? 0).clamp(0, 2)],
      );
    } catch (e) {
      debugPrint('[Noctune] no se pudo recuperar la cola: $e');
    }
  }

  void start() {
    _subs
      ..add(_p.sequenceStateStream.listen(_onSequence))
      ..add(_p.playingStream.listen((_) => _saveState()))
      ..add(_p.shuffleModeEnabledStream.listen((_) => _saveState()))
      ..add(_p.loopModeStream.listen((_) => _saveState()))
      ..add(_p.positionStream.listen(_onPosition));
    _periodic = Timer.periodic(const Duration(seconds: 10), (_) {
      if (_p.playing) _saveState();
    });
  }

  void _onSequence(SequenceState? s) {
    final ids = <int>[];
    for (final src in s?.sequence ?? const <IndexedAudioSource>[]) {
      final tag = src.tag;
      if (tag is MediaItem) {
        final id = int.tryParse(tag.id);
        if (id != null) ids.add(id);
      }
    }
    final tag = s?.currentSource?.tag;
    final current = tag is MediaItem ? tag.id : null;
    if (current != _currentId) {
      _currentId = current;
      _recorded = false;
      _saveState();
    }
    if (ids.isEmpty && _savedIds.isNotEmpty) {
      // El usuario vació la cola: que no vuelva al reiniciar.
      _savedIds = const [];
      _debounce?.cancel();
      _queue.saveQueue(const []).catchError((_) {});
    }
    if (ids.isNotEmpty && !listEquals(ids, _savedIds)) {
      _savedIds = ids;
      _debounce?.cancel();
      _debounce = Timer(const Duration(milliseconds: 500), () async {
        try {
          await _queue.saveQueue(ids);
          await _saveState();
        } catch (_) {}
      });
    }
  }

  Future<void> _saveState() async {
    if (_savedIds.isEmpty) return;
    try {
      await _queue.saveState(
        currentIndex: _p.currentIndex ?? 0,
        positionMs: _p.position.inMilliseconds,
        shuffle: _p.shuffleModeEnabled,
        loopMode: _p.loopMode.index,
      );
    } catch (_) {}
  }

  /// Cuenta como escuchada tras 30 s (o la mitad si la canción es más corta).
  void _onPosition(Duration pos) {
    final songId = int.tryParse(_currentId ?? '');
    if (songId == null) return;
    final dur = _p.duration;
    final half = dur == null
        ? const Duration(seconds: 30)
        : Duration(milliseconds: dur.inMilliseconds ~/ 2);
    final threshold = half < const Duration(seconds: 30)
        ? half
        : const Duration(seconds: 30);
    if (!_recorded && _p.playing && pos > Duration.zero && pos >= threshold) {
      _recorded = true;
      _history.record(songId, listenedMs: pos.inMilliseconds);
    } else if (_recorded && pos < const Duration(seconds: 2)) {
      _recorded = false; // la canción volvió a empezar (repetición)
    }
  }

  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _debounce?.cancel();
    _periodic?.cancel();
  }

  /// Guarda cola y posición ya mismo (al pasar la app a segundo plano).
  Future<void> saveNow() => _saveState();
}

final playbackPersistenceProvider = Provider<PlaybackPersistence>((ref) {
  final p = PlaybackPersistence(
    ref.watch(playerServiceProvider),
    ref.watch(queueDaoProvider),
    ref.watch(historyDaoProvider),
  );
  ref.onDispose(p.dispose);
  return p;
});

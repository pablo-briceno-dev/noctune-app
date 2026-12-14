import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noctune/core/audio/player_providers.dart';

const sleepFadeWindow = Duration(seconds: 10);

double fadeVolume(Duration left, {Duration window = sleepFadeWindow}) {
  if (left >= window) return 1.0;
  if (left <= Duration.zero) return 0.0;
  return left.inMilliseconds / window.inMilliseconds;
}

String formatRemaining(Duration d) {
  final total = d <= Duration.zero ? 0 : (d.inMilliseconds / 1000).ceil();
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = (total % 60).toString().padLeft(2, '0');
  return h > 0 ? '$h:${m.toString().padLeft(2, '0')}:$s' : '$m:$s';
}

class SleepTimerState {
  final Duration? remaining;
  final bool endOfTrack;

  const SleepTimerState({this.remaining, this.endOfTrack = false});

  bool get active => remaining != null || endOfTrack;
}

class SleepTimerController extends Notifier<SleepTimerState> {
  Timer? _timer;
  DateTime? _endAt;
  final _subs = <StreamSubscription<dynamic>>[];
  Duration? _lastLeft;
  int _lastSecond = -1;
  bool _fading = false;

  AudioPlayer get _player => ref.read(playerServiceProvider).player;

  @override
  SleepTimerState build() {
    ref.onDispose(_stopTimers);
    return const SleepTimerState();
  }

  void startMinutes(int minutes) {
    cancel();
    final d = Duration(minutes: minutes);
    _endAt = DateTime.now().add(d);
    state = SleepTimerState(remaining: d);
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _tick() {
    final left = _endAt!.difference(DateTime.now());
    if (left <= Duration.zero) {
      _finish();
      return;
    }
    if (left < sleepFadeWindow) _player.setVolume(fadeVolume(left));
    if (left.inSeconds != _lastSecond) {
      _lastSecond = left.inSeconds;
      state = SleepTimerState(remaining: left);
    }
  }

  /// Se detiene cuando termina la canción actual. Si el usuario salta a otra
  /// canción, el temporizador pasa a esperar el final de esa.
  void startEndOfTrack() {
    cancel();
    final p = _player;
    state = const SleepTimerState(endOfTrack: true);
    _subs
      ..add(p.positionStream.listen((pos) {
        final dur = p.duration;
        if (dur == null) return;
        final left = dur - pos;
        // Fin natural: quedaba casi nada y la posición volvió a empezar
        // (siguiente canción o repetición de la misma).
        final prev = _lastLeft;
        if (prev != null &&
            prev < const Duration(milliseconds: 1500) &&
            left > const Duration(seconds: 3)) {
          _finish();
          return;
        }
        _lastLeft = left;
        if (left < sleepFadeWindow) {
          _fading = true;
          p.setVolume(fadeVolume(left));
        } else if (_fading) {
          _fading = false;
          p.setVolume(1.0);
        }
      }))
      ..add(p.playerStateStream.listen((s) {
        if (s.processingState == ProcessingState.completed) _finish();
      }));
  }

  Future<void> _finish() async {
    _stopTimers();
    final p = _player;
    await p.pause();
    await p.setVolume(1.0);
    state = const SleepTimerState();
  }

  void cancel() {
    final wasActive = state.active;
    _stopTimers();
    if (wasActive) _player.setVolume(1.0);
    state = const SleepTimerState();
  }

  void _stopTimers() {
    _timer?.cancel();
    _timer = null;
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _endAt = null;
    _lastLeft = null;
    _lastSecond = -1;
    _fading = false;
  }
}

final sleepTimerProvider =
    NotifierProvider<SleepTimerController, SleepTimerState>(SleepTimerController.new);

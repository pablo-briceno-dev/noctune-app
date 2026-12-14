import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/theme/theme_providers.dart';

const speedPresets = [0.75, 1.0, 1.25, 1.5, 2.0];

String formatSpeed(double v) {
  final s = v.toStringAsFixed(2);
  return s.endsWith('0') ? s.substring(0, s.length - 1) : s;
}

class PlaybackSpeedNotifier extends Notifier<double> {
  static const _key = 'playback_speed';

  @override
  double build() =>
      (ref.watch(sharedPrefsProvider).getDouble(_key) ?? 1.0).clamp(0.5, 2.0);

  Future<void> apply() =>
      ref.read(playerServiceProvider).player.setSpeed(state);

  Future<void> set(double v) async {
    final s = (v.clamp(0.5, 2.0) * 20).round() / 20;
    state = s;
    await ref.read(sharedPrefsProvider).setDouble(_key, s);
    await ref.read(playerServiceProvider).player.setSpeed(s);
  }
}

final playbackSpeedProvider = NotifierProvider<PlaybackSpeedNotifier, double>(
  PlaybackSpeedNotifier.new,
);

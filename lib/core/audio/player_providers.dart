import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noctune/core/audio/player_service.dart';

final playerServiceProvider = Provider<PlayerService>((ref) {
  final service = PlayerService();
  ref.onDispose(service.dispose);
  return service;
});

AudioPlayer _p(Ref ref) => ref.watch(playerServiceProvider).player;

final sequenceStateProvider = StreamProvider<SequenceState?>(
  (ref) => _p(ref).sequenceStateStream,
);
final playingProvider = StreamProvider<bool>((ref) => _p(ref).playingStream);
final positionProvider = StreamProvider<Duration>(
  (ref) => _p(ref).positionStream,
);
final durationProvider = StreamProvider<Duration?>(
  (ref) => _p(ref).durationStream,
);
final shuffleProvider = StreamProvider<bool>(
  (ref) => _p(ref).shuffleModeEnabledStream,
);
final loopModeProvider = StreamProvider<LoopMode>(
  (ref) => _p(ref).loopModeStream,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/theme/theme_providers.dart';

/// "Seguir sonando al cerrar la app". Apagado por defecto: al deslizar la app
/// fuera de recientes se detiene todo. El código nativo (TaskRemovedService)
/// lee esta misma clave como "flutter.keep_playing_on_close".
class KeepPlayingOnCloseNotifier extends Notifier<bool> {
  static const key = 'keep_playing_on_close';

  @override
  bool build() => ref.watch(sharedPrefsProvider).getBool(key) ?? false;

  Future<void> set(bool value) async {
    state = value;
    await ref.read(sharedPrefsProvider).setBool(key, value);
  }
}

final keepPlayingOnCloseProvider =
    NotifierProvider<KeepPlayingOnCloseNotifier, bool>(
      KeepPlayingOnCloseNotifier.new,
    );

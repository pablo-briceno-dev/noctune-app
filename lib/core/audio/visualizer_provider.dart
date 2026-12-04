import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/theme/theme_providers.dart';
import 'package:permission_handler/permission_handler.dart';

class VisualizerEnabledNotifier extends Notifier<bool> {
  static const _key = 'visualizer_enabled';

  @override
  bool build() => ref.watch(sharedPrefsProvider).getBool(_key) ?? false;

  /// Devuelve false si el usuario no concedió el permiso.
  Future<bool> set(bool enabled) async {
    if (enabled) {
      final status = await Permission.microphone.request();
      if (!status.isGranted) {
        if (status.isPermanentlyDenied) await openAppSettings();
        return false;
      }
    }
    state = enabled;
    await ref.read(sharedPrefsProvider).setBool(_key, enabled);
    return true;
  }
}

final visualizerEnabledProvider =
    NotifierProvider<VisualizerEnabledNotifier, bool>(
      VisualizerEnabledNotifier.new,
    );

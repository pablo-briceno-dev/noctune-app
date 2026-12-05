import 'package:flutter/services.dart';

/// Puente con android.media.audiofx.Visualizer (solo Android).
class VisualizerService {
  static const _method = MethodChannel('dev.pablobriceno.noctune/visualizer');
  static const _events = EventChannel(
    'dev.pablobriceno.noctune/visualizer_levels',
  );

  static Future<bool> start(int sessionId) async {
    try {
      return await _method.invokeMethod<bool>('start', {
            'sessionId': sessionId,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<void> stop() async {
    try {
      await _method.invokeMethod<void>('stop');
    } catch (_) {}
  }

  /// 32 bandas de frecuencia (graves al principio), valores de 0 a 1.
  static Stream<List<double>> get levels =>
      _events.receiveBroadcastStream().map((e) => (e as List).cast<double>());
}

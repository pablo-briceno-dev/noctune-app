import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/audio/visualizer_provider.dart';
import 'package:noctune/core/audio/visualizer_service.dart';
import 'package:noctune/core/theme/tokens.dart';

class _Ripple {
  final double strength;
  final bool bass;

  _Ripple(this.strength, {required this.bass});

  double age = 0;
  double get life => bass ? 1.6 : 2.8;
}

class _Live {
  final ripples = <_Ripple>[];
}

/// Dos capas, sin ondulaciones:
///  - Fondo: ondas circulares suaves y finas que se expanden despacio con la música.
///  - Graves: cuando suena un bajo, nace una onda de borde grueso y brillante
///    (con halo) y la carátula da un latido.
/// Si el visualizador no entrega datos, hace ese mismo latido a un ritmo fijo.
class ReactiveCover extends ConsumerStatefulWidget {
  final double radius;
  final Widget child;

  const ReactiveCover({super.key, required this.radius, required this.child});

  @override
  ConsumerState<ReactiveCover> createState() => _ReactiveCoverState();
}

class _ReactiveCoverState extends ConsumerState<ReactiveCover>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _live = _Live();
  final _tick = ValueNotifier<int>(0);
  late final Ticker _ticker;
  StreamSubscription<List<double>>? _sub;

  // Energía por banda (0..1) con ganancia automática independiente.
  double _tLow = 0, _tMid = 0, _tHigh = 0, _energy = 0;
  double _pLow = 0.3, _pMid = 0.3, _pHigh = 0.3;
  // Detección de golpes por flujo espectral.
  List<double> _prev = const [];
  double _fluxAvg = 0, _fluxPeak = 0.05, _lowFluxAvg = 0, _lowFluxPeak = 0.05;

  double _clock = 0, _prevClock = 0;
  double _lastBass = -1, _lastAmbient = -1, _lastSignal = -100, _nextBreath = 0;
  double _p1 = 0, _p2 = 0, _p2At = -1, _p2Str = 0;
  bool _playing = false, _wasActive = false, _loggedFirst = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick)..start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startVisualizer());
  }

  Future<void> _startVisualizer() async {
    if (!mounted || _sub != null || !ref.read(visualizerEnabledProvider)) {
      return;
    }
    final player = ref.read(playerServiceProvider).player;
    int? session = player.androidAudioSessionId;
    session ??= await player.androidAudioSessionIdStream
        .firstWhere((id) => id != null)
        .timeout(const Duration(seconds: 3), onTimeout: () => null);
    if (session == null || !mounted) {
      debugPrint('[Noctune/visualizer] sin audioSessionId');
      return;
    }
    final ok = await VisualizerService.start(session);
    debugPrint('[Noctune/visualizer] start(session=$session) -> $ok');
    if (!ok || !mounted) return;
    _sub = VisualizerService.levels.listen(_onFft);
  }

  void _onFft(List<double> raw) {
    if (!_loggedFirst) {
      _loggedFirst = true;
      debugPrint('[Noctune/visualizer] primer frame (${raw.length} bandas)');
    }
    var frameMax = 0.0;
    for (final v in raw) {
      if (v > frameMax) frameMax = v;
    }
    if (frameMax > 0.02) _lastSignal = _clock;

    double band(int a, int b) {
      final e = math.min(b, raw.length);
      if (e <= a) return 0;
      var s = 0.0;
      for (var i = a; i < e; i++) {
        s += raw[i];
      }
      return s / (e - a);
    }

    final low = band(0, 8); // ~40-170 Hz
    final mid = band(8, 20);
    final high = band(20, 32);
    _pLow = math.max(_pLow * 0.995, low);
    _pMid = math.max(_pMid * 0.995, mid);
    _pHigh = math.max(_pHigh * 0.995, high);
    _tLow = (low / math.max(_pLow, 0.12)).clamp(0.0, 1.0);
    _tMid = (mid / math.max(_pMid, 0.12)).clamp(0.0, 1.0);
    _tHigh = (high / math.max(_pHigh, 0.12)).clamp(0.0, 1.0);
    _energy = (_tLow + _tMid + _tHigh) / 3;

    // Flujo espectral: cuánto subió el espectro desde la lectura anterior.
    var flux = 0.0, lowFlux = 0.0;
    if (_prev.length == raw.length) {
      for (var i = 0; i < raw.length; i++) {
        final d = raw[i] - _prev[i];
        if (d > 0) {
          flux += d;
          if (i < 8) lowFlux += d;
        }
      }
      flux /= raw.length;
      lowFlux /= 8;
    }
    _prev = List.of(raw);
    _fluxPeak = math.max(_fluxPeak * 0.995, flux);
    _lowFluxPeak = math.max(_lowFluxPeak * 0.995, lowFlux);

    final bassOnset =
        lowFlux > _lowFluxAvg * 1.6 + 0.02 && _clock - _lastBass > 0.2;
    final anyOnset =
        flux > _fluxAvg * 1.5 + 0.012 && _clock - _lastAmbient > 0.35;
    if (bassOnset) {
      _spawnBass((lowFlux / math.max(_lowFluxPeak, 0.05)).clamp(0.4, 1.0));
    } else if (anyOnset) {
      _spawnAmbient(
        0.5 + 0.5 * (flux / math.max(_fluxPeak, 0.05)).clamp(0.0, 1.0),
      );
    }
    _fluxAvg = _fluxAvg * 0.92 + flux * 0.08;
    _lowFluxAvg = _lowFluxAvg * 0.92 + lowFlux * 0.08;
  }

  void _spawnAmbient(double strength) {
    _lastAmbient = _clock;
    _live.ripples.add(_Ripple(strength, bass: false));
    final ambient = _live.ripples.where((r) => !r.bass).toList();
    if (ambient.length > 4) _live.ripples.remove(ambient.first);
  }

  void _spawnBass(double strength) {
    _lastBass = _clock;
    _live.ripples.add(_Ripple(strength, bass: true));
    final bass = _live.ripples.where((r) => r.bass).toList();
    if (bass.length > 3) _live.ripples.remove(bass.first);
    _p1 = math.max(_p1, strength); // latido de la carátula
    _p2At = _clock + 0.16;
    _p2Str = strength * 0.6;
  }

  void _onTick(Duration elapsed) {
    _clock = elapsed.inMicroseconds / 1e6;
    final dt = (_clock - _prevClock).clamp(0.0, 0.1);
    _prevClock = _clock;

    final fallback = _playing && _clock - _lastSignal > 2.0;
    if (fallback && _clock >= _nextBreath) {
      _spawnBass(0.5); // respaldo sin señal real
      _nextBreath = _clock + 0.85;
    }
    // Siempre hay ondas suaves de fondo mientras suena música.
    if (!fallback &&
        _playing &&
        _energy > 0.15 &&
        _clock - _lastAmbient > 0.9) {
      _spawnAmbient(0.5 + 0.3 * _energy);
    }

    if (_p2At > 0 && _clock >= _p2At) {
      _p2 = math.max(_p2, _p2Str);
      _p2At = -1;
    }
    final decay = math.exp(-dt * 10);
    _p1 *= decay;
    _p2 *= decay;
    for (final r in _live.ripples) {
      r.age += dt;
    }
    _live.ripples.removeWhere((r) => r.age > r.life);

    final active = _live.ripples.isNotEmpty || _p1 > 0.001 || _p2 > 0.001;
    if (active || _wasActive) _tick.value++;
    _wasActive = active;
  }

  /// Con la pantalla apagada o la app en segundo plano no hay nada que dibujar:
  /// se detiene la captura de audio (ahorra batería) y se retoma al volver.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startVisualizer();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _sub?.cancel();
      _sub = null;
      _loggedFirst = false;
      VisualizerService.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    VisualizerService.stop();
    _ticker.dispose();
    _tick.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _playing = ref.watch(playingProvider).value ?? false;
    final glow = context.tokens.accent;
    return AnimatedBuilder(
      animation: _tick,
      child: widget.child,
      builder: (context, child) => Transform.scale(
        scale: 1 + 0.04 * _p1 + 0.025 * _p2,
        child: Stack(
          fit: StackFit.expand,
          children: [
            child!,
            IgnorePointer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.radius),
                child: CustomPaint(
                  painter: _ReactivePainter(_live, _tick, glow),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReactivePainter extends CustomPainter {
  _ReactivePainter(this.live, Listenable repaint, this.glow)
    : super(repaint: repaint);
  final _Live live;
  final Color glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final s = size.shortestSide;
    final maxR = size.longestSide * 0.78;

    // Fondo: círculos finos y tenues que se abren despacio.
    for (final r in live.ripples) {
      if (r.bass) continue;
      final t = (r.age / r.life).clamp(0.0, 1.0);
      final eased = 1 - math.pow(1 - t, 1.6).toDouble();
      final alpha = 0.20 * r.strength * math.pow(1 - t, 1.2);
      canvas.drawCircle(
        center,
        s * 0.10 + eased * maxR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0)),
      );
    }

    // Graves: borde grueso y brillante, con halo del color de acento.
    for (final r in live.ripples) {
      if (!r.bass) continue;
      final t = (r.age / r.life).clamp(0.0, 1.0);
      final eased = 1 - math.pow(1 - t, 2.2).toDouble();
      final fade = math.pow(1 - t, 1.3).toDouble();
      final width = (5 + 6 * r.strength) * (1 - t * 0.7);
      final radius = s * 0.08 + eased * maxR;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width * 2.2
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12)
          ..color = glow.withValues(
            alpha: (0.55 * r.strength * fade).clamp(0.0, 1.0),
          ),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..color = Colors.white.withValues(
            alpha: (0.9 * fade).clamp(0.0, 1.0),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_ReactivePainter old) => true;
}

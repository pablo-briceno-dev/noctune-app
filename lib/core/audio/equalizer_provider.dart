import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noctune/core/audio/eq_presets.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/theme/theme_providers.dart';

class EqState {
  final bool supported;
  final bool ready;
  final bool enabled;
  final String presetId;
  final List<double> gains;
  final List<double> frequencies;
  final double minDb;
  final double maxDb;

  const EqState({
    this.supported = false,
    this.ready = false,
    this.enabled = false,
    this.presetId = 'flat',
    this.gains = const [],
    this.frequencies = const [],
    this.minDb = -12,
    this.maxDb = 12,
  });

  EqState copyWith({
    bool? ready,
    bool? enabled,
    String? presetId,
    List<double>? gains,
    List<double>? frequencies,
    double? minDb,
    double? maxDb,
  }) => EqState(
    supported: supported,
    ready: ready ?? this.ready,
    enabled: enabled ?? this.enabled,
    presetId: presetId ?? this.presetId,
    gains: gains ?? this.gains,
    frequencies: frequencies ?? this.frequencies,
    minDb: minDb ?? this.minDb,
    maxDb: maxDb ?? this.maxDb,
  );
}

class EqualizerController extends Notifier<EqState> {
  static const _kEnabled = 'eq_enabled';
  static const _kPreset = 'eq_preset';
  static const _kGains = 'eq_gains';

  AndroidEqualizerParameters? _params;
  Future<void>? _initFuture;

  AndroidEqualizer? get _eq => ref.read(playerServiceProvider).equalizer;

  @override
  EqState build() => EqState(
    supported:
        Platform.isAndroid && ref.read(playerServiceProvider).equalizer != null,
  );

  /// Android entrega las bandas cuando ya hay audio cargado; mientras tanto
  /// queda esperando en segundo plano. Se puede llamar varias veces
  Future<void> init() => _initFuture ??= _init();

  Future<void> _init() async {
    final eq = _eq;
    if (eq == null) return;
    final params = await eq.parameters;
    _params = params;
    final n = params.bands.length;
    final prefs = ref.read(sharedPrefsProvider);

    var gains = List<double>.filled(n, 0);
    final stored = prefs.getString(_kGains);
    if (stored != null) {
      try {
        final list = [
          for (final e in jsonDecode(stored) as List) (e as num).toDouble(),
        ];
        if (list.length == n) gains = list;
      } catch (_) {}
    }
    gains = [
      for (final g in gains) g.clamp(params.minDecibels, params.maxDecibels),
    ];
    final enabled = prefs.getBool(_kEnabled) ?? false;

    await eq.setEnabled(enabled);
    for (var i = 0; i < n; i++) {
      await params.bands[i].setGain(gains[i]);
    }
    state = state.copyWith(
      ready: true,
      enabled: enabled,
      presetId: prefs.getString(_kPreset) ?? 'flat',
      gains: gains,
      frequencies: [for (final b in params.bands) b.centerFrequency],
      minDb: params.minDecibels,
      maxDb: params.maxDecibels,
    );
  }

  void _save() {
    final prefs = ref.read(sharedPrefsProvider);
    prefs.setBool(_kEnabled, state.enabled);
    prefs.setString(_kPreset, state.presetId);
    prefs.setString(_kGains, jsonEncode(state.gains));
  }

  Future<void> setEnabled(bool value) async {
    await _eq?.setEnabled(value);
    state = state.copyWith(enabled: value);
    _save();
  }

  void setGain(int band, double db) {
    final params = _params;
    if (params == null || band >= params.bands.length) return;
    params.bands[band].setGain(db);
    final gains = List.of(state.gains)..[band] = db;
    state = state.copyWith(gains: gains, presetId: 'custom');
    _save();
  }

  Future<void> applyPreset(String id) async {
    final params = _params;
    if (params == null) return;
    final preset = eqPresets.firstWhere((p) => p.id == id);
    final gains = [
      for (final g in resampleGains(preset.gains5, params.bands.length))
        g.clamp(state.minDb, state.maxDb),
    ];
    for (var i = 0; i < gains.length; i++) {
      await params.bands[i].setGain(gains[i]);
    }
    if (!state.enabled) await _eq?.setEnabled(true);
    state = state.copyWith(enabled: true, presetId: id, gains: gains);
    _save();
  }
}

final equalizerProvider = NotifierProvider<EqualizerController, EqState>(
  EqualizerController.new,
);

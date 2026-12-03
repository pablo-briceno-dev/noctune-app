import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPrefsProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPrefsProvider sin override'),
);

class ThemeSettings {
  final ThemeMode mode;
  final Color accent;

  const ThemeSettings({required this.mode, required this.accent});

  ThemeSettings copyWith({ThemeMode? mode, Color? accent}) =>
      ThemeSettings(mode: mode ?? this.mode, accent: accent ?? this.accent);
}

class ThemeSettingsNotifier extends Notifier<ThemeSettings> {
  static const _kMode = 'theme_mode';
  static const _kAccent = 'accent_color';

  @override
  ThemeSettings build() {
    final prefs = ref.watch(sharedPrefsProvider);
    final modeIndex = (prefs.getInt(_kMode) ?? ThemeMode.system.index).clamp(
      0,
      ThemeMode.values.length - 1,
    );
    final accent = prefs.getInt(_kAccent);
    return ThemeSettings(
      mode: ThemeMode.values[modeIndex],
      accent: accent == null ? AppTheme.defaultAccent : Color(accent),
    );
  }

  void setMode(ThemeMode mode) {
    state = state.copyWith(mode: mode);
    ref.read(sharedPrefsProvider).setInt(_kMode, mode.index);
  }

  void setAccent(Color color) {
    state = state.copyWith(accent: color);
    ref.read(sharedPrefsProvider).setInt(_kAccent, color.toARGB32());
  }
}

final themeSettingsProvider =
    NotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
      ThemeSettingsNotifier.new,
    );

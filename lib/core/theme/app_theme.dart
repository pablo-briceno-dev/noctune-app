import 'dart:math' as math show min;

import 'package:flutter/material.dart';
import 'package:noctune/core/theme/tokens.dart';

class AppTheme {
  static const defaultAccent = Color(0xFFFF7A59); // coral
  static const accents = <Color>[
    Color(0xFFFF7A59), // coral
    Color(0xFF7DD3B0), // menta
    Color(0xFF6EA8FE), // azul
    Color(0xFFA78BFA), // violeta
    Color(0xFFF2C14E), // mostaza
    Color(0xFFF472B6), // rosa
  ];

  static const _ink = Color(0xFF0F1020);

  static ThemeData dark(Color accent) => _build(Brightness.dark, accent);
  static ThemeData light(Color accent) => _build(Brightness.light, accent);

  /// En modo claro un acento brillante no da contraste como texto o botón:
  /// se oscurece solo lo necesario.
  static Color _forLight(Color c) {
    final hsl = HSLColor.fromColor(c);
    return hsl.withLightness(math.min(hsl.lightness, 0.40)).toColor();
  }

  static ThemeData _build(Brightness b, Color accent) {
    final dark = b == Brightness.dark;
    final bg = dark ? const Color(0xFF0F1020) : const Color(0xFFFAF6F0);
    final surface = dark ? const Color(0xFF1A1B33) : Colors.white;
    final surface2 = dark ? const Color(0xFF23244A) : const Color(0xFFEFE9E0);
    final text = dark ? const Color(0xFFECEAF6) : const Color(0xFF16161D);
    final muted = dark ? const Color(0xFF9A9CC0) : const Color(0xFF65657A);
    final primary = dark ? accent : _forLight(accent);
    final onPrimary = dark ? _ink : Colors.white;

    final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: b)
        .copyWith(
          primary: primary,
          onPrimary: onPrimary,
          surface: surface,
          onSurface: text,
          onSurfaceVariant: muted,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      extensions: [
        NoctuneTokens(surface2: surface2, muted: muted, accent: accent),
      ],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withValues(alpha: 0.16),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: muted),
        ),
      ),
      sliderTheme: const SliderThemeData(
        trackHeight: 4,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: muted.withValues(alpha: 0.3)),
        selectedColor: primary,
        labelStyle: TextStyle(fontWeight: FontWeight.w600, color: text),
        secondaryLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: onPrimary,
        ),
        checkmarkColor: onPrimary,
      ),
    );
  }
}

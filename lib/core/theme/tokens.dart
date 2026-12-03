import 'package:flutter/material.dart';

@immutable
class NoctuneTokens extends ThemeExtension<NoctuneTokens> {
  const NoctuneTokens({
    required this.surface2,
    required this.muted,
    required this.accent,
  });

  final Color surface2; // tarjetas elevadas, mini player
  final Color muted; // texto secundario
  final Color accent; // acento "puro" (para rellenos y carátulas)

  @override
  NoctuneTokens copyWith({Color? surface2, Color? muted, Color? accent}) =>
      NoctuneTokens(
        surface2: surface2 ?? this.surface2,
        muted: muted ?? this.muted,
        accent: accent ?? this.accent,
      );

  @override
  NoctuneTokens lerp(ThemeExtension<NoctuneTokens>? other, double t) {
    if (other is! NoctuneTokens) return this;
    return NoctuneTokens(
      surface2: Color.lerp(surface2, other.surface2, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
    );
  }
}

extension TokensX on BuildContext {
  NoctuneTokens get tokens => Theme.of(this).extension<NoctuneTokens>()!;
}
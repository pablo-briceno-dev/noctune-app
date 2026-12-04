import 'package:flutter/material.dart';
import 'package:noctune/core/theme/tokens.dart';

/// Carátula provisional: degradado del acento. Se reemplaza por la
/// carátula real cuando exista el escáner de biblioteca.
class ArtPlaceholder extends StatelessWidget {
  final double? size;
  final double radius;
  
  const ArtPlaceholder({super.key, this.size, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [t.accent, Color.lerp(t.accent, t.surface2, 0.75)!],
        ),
      ),
      child: Icon(
        Icons.music_note,
        size: size == null ? 72 : size! * 0.45,
        color: Colors.white.withValues(alpha: 0.75),
      ),
    );
  }
}

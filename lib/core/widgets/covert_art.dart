import 'dart:io';

import 'package:flutter/material.dart';
import 'package:noctune/core/widgets/art_placeholder.dart';

/// Carátula real desde un archivo; si no hay o falla, muestra el degradado.
class CoverArt extends StatelessWidget {
  final String? path;
  final double? size;
  final double radius;

  const CoverArt({super.key, this.path, this.size, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    final fallback = ArtPlaceholder(size: size, radius: radius);
    if (path == null) return fallback;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.file(
        File(path!),
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: ((size ?? 600) * dpr).round(),
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

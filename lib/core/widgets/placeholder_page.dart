import 'package:flutter/material.dart';
import 'package:noctune/core/theme/tokens.dart';

class PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String message;

  const PlaceholderPage({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: context.tokens.muted),
            const SizedBox(height: 12),
            Text(message, style: TextStyle(color: context.tokens.muted)),
          ],
        ),
      ),
    );
  }
}

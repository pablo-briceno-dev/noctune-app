import 'package:flutter/material.dart';
import 'package:noctune/core/widgets/placeholder_page.dart';

class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) => const PlaceholderPage(
    title: 'Listas',
    icon: Icons.queue_music,
    message: 'Próximamente: playlists y favoritos',
  );
}

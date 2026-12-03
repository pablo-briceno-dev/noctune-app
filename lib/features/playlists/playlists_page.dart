import 'package:flutter/material.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/widgets/placeholder_page.dart';

class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) => PlaceholderPage(
    title: context.l10n.playlistsTitle,
    icon: Icons.queue_music,
    message: context.l10n.playlistsPlaceholder,
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/database_providers.dart';
import 'package:noctune/core/l10n/l10n_x.dart';

Future<String?> promptPlaylistName(BuildContext context, {String? initial}) {
  final controller = TextEditingController(text: initial);
  final l = context.l10n;
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(initial == null ? l.newPlaylist : l.rename),
      content: TextField(
        controller: controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: l.playlistName),
        onSubmitted: (value) => Navigator.pop(ctx, value.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, controller.text.trim()),
          child: Text(initial == null ? l.create : l.save),
        ),
      ],
    ),
  );
}

Future<bool> confirmDeletePlaylist(BuildContext context) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l.deletePlaylistTitle),
      content: Text(l.deletePlaylistBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l.delete),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Elegir una lista existente o crear una nueva y añadir las canciones
Future<void> showAddToPlaylistSheet(
  BuildContext context,
  WidgetRef ref,
  List<int> songIds,
) async {
  final l = context.l10n;
  final dao = ref.read(playlistsDaoProvider);
  final playlists = await dao.watchAll().first;
  if (!context.mounted) return;

  final choice = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            leading: const Icon(Icons.add),
            title: Text(l.newPlaylist),
            onTap: () => Navigator.pop(ctx, -1),
          ),
          for (final p in playlists)
            ListTile(
              leading: const Icon(Icons.queue_music),
              title: Text(p.name),
              onTap: () => Navigator.pop(ctx, p.id),
            ),
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;

  int id;
  String name;
  if (choice == -1) {
    final n = await promptPlaylistName(context);
    if (n == null || n.isEmpty) return;
    id = await dao.create(n);
    name = n;
  } else {
    id = choice;
    name = playlists.firstWhere((p) => p.id == choice).name;
  }
  await dao.addSongs(id, songIds);
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l.addedToPlaylist(name))));
  }
}

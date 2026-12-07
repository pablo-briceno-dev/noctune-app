import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/database_providers.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/utils/directory_picker.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/settings/presentation/widgets/settings_widgets.dart';

class ExcludedFoldersPage extends ConsumerWidget {
  const ExcludedFoldersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = context.tokens;
    final dao = ref.watch(songsDaoProvider);
    final folders =
        ref.watch(excludedFoldersProvider).value ?? const <String>[];

    Future<void> add() async {
      try {
        final dir = await pickMusicFolder();
        if (dir != null) {
          await dao.addExcluded(dir);
          ref.read(scanControllerProvider.notifier).scan();
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l.folderNotReadable)));
        }
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.excludedFoldersTitle),
        actions: [
          IconButton(
            tooltip: l.excludeFolder,
            icon: const Icon(Icons.add),
            onPressed: add,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 16),
            child: Text(
              l.excludedFoldersHelp,
              style: TextStyle(color: t.muted),
            ),
          ),
          if (folders.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 32),
              child: Column(
                children: [
                  Icon(Icons.folder_off_outlined, size: 48, color: t.muted),
                  const SizedBox(height: 12),
                  Text(l.excludedEmpty, style: TextStyle(color: t.muted)),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: add,
                    icon: const Icon(Icons.add),
                    label: Text(l.excludeFolder),
                  ),
                ],
              ),
            )
          else
            SettingsGroup(
              title: l.excludedFoldersTitle,
              children: [
                for (final f in folders)
                  ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
                    leading: const SettingsBadge(Icons.folder_off_outlined),
                    title: Text(
                      f,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                    trailing: IconButton(
                      tooltip: l.removeExclusion,
                      icon: const Icon(Icons.close),
                      onPressed: () async {
                        await dao.removeExcluded(f);
                        ref.read(scanControllerProvider.notifier).scan();
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

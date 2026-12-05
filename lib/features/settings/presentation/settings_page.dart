import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/audio/visualizer_provider.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/l10n/locale_provider.dart';
import 'package:noctune/core/theme/app_theme.dart';
import 'package:noctune/core/theme/theme_providers.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/utils/directory_picker.dart';
import 'package:noctune/features/library/application/library_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(themeSettingsProvider);
    final notifier = ref.read(themeSettingsProvider.notifier);
    final locale = ref.watch(localeProvider);
    final scheme = Theme.of(context).colorScheme;

    Widget section(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Text(
        t,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: context.tokens.muted,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        children: [
          section(l.settingsAppearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto),
                  label: Text(l.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode),
                  label: Text(l.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode),
                  label: Text(l.themeDark),
                ),
              ],
              selected: {settings.mode},
              onSelectionChanged: (s) => notifier.setMode(s.first),
            ),
          ),
          section(l.settingsAccent),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final c in AppTheme.accents)
                  Semantics(
                    button: true,
                    selected: c.toARGB32() == settings.accent.toARGB32(),
                    label: l.accentColorLabel,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => notifier.setAccent(c),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            width: 3,
                            color: c.toARGB32() == settings.accent.toARGB32()
                                ? scheme.onSurface
                                : Colors.transparent,
                          ),
                        ),
                        child: c.toARGB32() == settings.accent.toARGB32()
                            ? const Icon(Icons.check, color: Color(0xFF0F1020))
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          section(l.settingsLanguage),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'system', label: Text(l.languageSystem)),
                ButtonSegment(value: 'es', label: Text(l.languageSpanish)),
                ButtonSegment(value: 'en', label: Text(l.languageEnglish)),
              ],
              selected: {locale?.languageCode ?? 'system'},
              onSelectionChanged: (s) => ref
                  .read(localeProvider.notifier)
                  .set(s.first == 'system' ? null : Locale(s.first)),
            ),
          ),
          if (Platform.isAndroid) ...[
            section(l.settingsPlayback),
            SwitchListTile(
              title: Text(l.visualizerTitle),
              subtitle: Text(l.visualizerSubtitle),
              value: ref.watch(visualizerEnabledProvider),
              onChanged: (v) async {
                final ok = await ref
                    .read(visualizerEnabledProvider.notifier)
                    .set(v);
                if (!ok && context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l.visualizerDenied)));
                }
              },
            ),
          ],
          section(l.settingsLibrary),
          for (final f in ref.watch(musicFoldersProvider))
            ListTile(
              title: Text(
                f.toString(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                tooltip: l.removeFolder,
                icon: const Icon(Icons.close),
                onPressed: () =>
                    ref.read(musicFoldersProvider.notifier).remove(f),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.create_new_folder_outlined),
            title: Text(l.addFolder),
            onTap: () async {
              try {
                final dir = await pickMusicFolder();
                if (dir != null) {
                  ref.read(musicFoldersProvider.notifier).add(dir);
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(l.folderNotReadable)));
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: Text(l.rescan),
            onTap: () => ref.read(scanControllerProvider.notifier).scan(),
          ),
        ],
      ),
    );
  }
}

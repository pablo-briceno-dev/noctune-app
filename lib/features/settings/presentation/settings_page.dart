import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:noctune/core/audio/keep_playing.dart';
import 'package:noctune/core/audio/visualizer_provider.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/l10n/locale_provider.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/theme/app_theme.dart';
import 'package:noctune/core/theme/theme_providers.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/utils/directory_picker.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/settings/presentation/widgets/settings_widgets.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = ref.watch(themeSettingsProvider);
    final themeCtl = ref.read(themeSettingsProvider.notifier);
    final locale = ref.watch(localeProvider);
    final scan = ref.watch(scanSettingsProvider);
    final scanCtl = ref.read(scanSettingsProvider.notifier);
    final scanState = ref.watch(scanControllerProvider);
    final folders = ref.watch(musicFoldersProvider);
    final excluded =
        ref.watch(excludedFoldersProvider).value ?? const <String>[];
    final songCount = ref.watch(songsProvider).value?.length ?? 0;
    final scheme = Theme.of(context).colorScheme;
    final t = context.tokens;

    bool isAccent(Color c) => c.toARGB32() == theme.accent.toARGB32();

    Future<void> addFolder() async {
      try {
        final dir = await pickMusicFolder();
        if (dir != null) {
          ref.read(musicFoldersProvider.notifier).add(dir);
          ref.read(scanControllerProvider.notifier).scan();
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l.folderNotReadable)));
        }
      }
    }

    final scanSubtitle = scanState.scanning
        ? (scanState.walking || scanState.total == 0
              ? l.scanWalking
              : l.scanProgress(scanState.done, scanState.total))
        : l.songCount(songCount);

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          SettingsGroup(
            title: l.sectionAppearance,
            children: [
              SettingsControl(
                icon: Icons.brightness_6_outlined,
                title: l.themeLabel,
                child: SizedBox(
                  width: double.infinity,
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
                    selected: {theme.mode},
                    onSelectionChanged: (s) => themeCtl.setMode(s.first),
                  ),
                ),
              ),
              SettingsControl(
                icon: Icons.palette_outlined,
                title: l.accentColorLabel,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final c in AppTheme.accents)
                      Semantics(
                        button: true,
                        selected: isAccent(c),
                        label: l.accentColorLabel,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => themeCtl.setAccent(c),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(
                                width: 3,
                                color: isAccent(c)
                                    ? scheme.onSurface
                                    : Colors.transparent,
                              ),
                            ),
                            child: isAccent(c)
                                ? const Icon(
                                    Icons.check,
                                    color: Color(0xFF0F1020),
                                  )
                                : null,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SettingsControl(
                icon: Icons.language,
                title: l.languageLabel,
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'system',
                        label: Text(l.languageSystem),
                      ),
                      ButtonSegment(
                        value: 'es',
                        label: Text(l.languageSpanish),
                      ),
                      ButtonSegment(
                        value: 'en',
                        label: Text(l.languageEnglish),
                      ),
                    ],
                    selected: {locale?.languageCode ?? 'system'},
                    onSelectionChanged: (s) => ref
                        .read(localeProvider.notifier)
                        .set(s.first == 'system' ? null : Locale(s.first)),
                  ),
                ),
              ),
            ],
          ),
          if (Platform.isAndroid)
            SettingsGroup(
              title: l.sectionPlayback,
              children: [
                SettingsTile(
                  icon: Icons.equalizer,
                  title: l.equalizerTitle,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.equalizer),
                ),
                SettingsSwitchTile(
                  icon: Icons.graphic_eq,
                  title: l.visualizerTitle,
                  subtitle: l.visualizerSubtitle,
                  value: ref.watch(visualizerEnabledProvider),
                  onChanged: (v) async {
                    final ok = await ref
                        .read(visualizerEnabledProvider.notifier)
                        .set(v);
                    if (!ok && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l.visualizerDenied)),
                      );
                    }
                  },
                ),
                SettingsSwitchTile(
                  icon: Icons.power_settings_new,
                  title: l.keepPlayingTitle,
                  subtitle: l.keepPlayingSubtitle,
                  value: ref.watch(keepPlayingOnCloseProvider),
                  onChanged: ref.read(keepPlayingOnCloseProvider.notifier).set,
                ),
              ],
            ),
          SettingsGroup(
            title: l.sectionLibrary,
            children: [
              SettingsSwitchTile(
                icon: Icons.travel_explore,
                title: l.scanAllTitle,
                subtitle: scan.scanAll ? l.scanAllOn : l.scanAllOff,
                value: scan.scanAll,
                onChanged: scanCtl.setScanAll,
              ),
              if (!scan.scanAll) ...[
                for (final f in folders)
                  ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(16, 0, 8, 0),
                    leading: SettingsBadge(Icons.folder_outlined),
                    title: Text(
                      f,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14),
                    ),
                    trailing: IconButton(
                      tooltip: l.removeFolder,
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        ref.read(musicFoldersProvider.notifier).remove(f);
                        ref.read(scanControllerProvider.notifier).scan();
                      },
                    ),
                  ),
                SettingsTile(
                  icon: Icons.create_new_folder_outlined,
                  title: l.addFolder,
                  onTap: addFolder,
                ),
              ],
              SettingsControl(
                icon: Icons.timer_outlined,
                title: l.minDurationTitle,
                subtitle: l.minDurationSubtitle,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final s in const [0, 30, 40, 50, 60])
                      ChoiceChip(
                        label: Text(
                          s == 0 ? l.durationOff : l.durationSeconds(s),
                        ),
                        selected: scan.minDurationSec == s,
                        showCheckmark: false,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: scan.minDurationSec == s
                              ? scheme.onPrimary
                              : null,
                        ),
                        onSelected: (_) => scanCtl.setMinDuration(s),
                      ),
                  ],
                ),
              ),
              SettingsSwitchTile(
                icon: Icons.chat_bubble_outline,
                title: l.ignoreAppFoldersTitle,
                subtitle: l.ignoreAppFoldersSubtitle,
                value: scan.ignoreAppFolders,
                onChanged: scanCtl.setIgnoreAppFolders,
              ),
              SettingsTile(
                icon: Icons.folder_off_outlined,
                title: l.excludedFoldersTitle,
                subtitle: l.excludedCount(excluded.length),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.toSettingsExcluded()),
              ),
              SettingsTile(
                icon: Icons.refresh,
                title: l.rescan,
                subtitle: scanSubtitle,
                trailing: scanState.scanning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : null,
                onTap: scanState.scanning
                    ? null
                    : () => ref.read(scanControllerProvider.notifier).scan(),
              ),
              SettingsTile(
                icon: Icons.restart_alt,
                title: l.fullRescan,
                subtitle: l.fullRescanSubtitle,
                onTap: scanState.scanning
                    ? null
                    : () => ref
                          .read(scanControllerProvider.notifier)
                          .scan(full: true),
              ),
            ],
          ),
          SettingsGroup(
            title: l.sectionAbout,
            children: [
              SettingsTile(
                icon: Icons.music_note,
                title: 'Noctune',
                subtitle: l.aboutTagline,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              '♪',
              style: TextStyle(color: t.muted.withValues(alpha: 0.5)),
            ),
          ),
        ],
      ),
    );
  }
}

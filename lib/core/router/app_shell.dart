import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:noctune/core/audio/equalizer_provider.dart';
import 'package:noctune/core/audio/playback_persistence.dart';
import 'package:noctune/core/audio/playback_speed.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/player/presentation/mini_player.dart';
import 'package:permission_handler/permission_handler.dart';

class AppShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell shell;

  const AppShell({super.key, required this.shell});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startup();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      ref.read(playbackPersistenceProvider).saveNow();
    }
  }

  Future<void> _startup() async {
    final persistence = ref.read(playbackPersistenceProvider);
    await persistence.restore();
    persistence.start();
    await ref.read(playbackSpeedProvider.notifier).apply();
    unawaited(ref.read(equalizerProvider.notifier).init());
    if (Platform.isAndroid) await Permission.notification.request();
    if (!mounted) return;
    await ref.read(scanControllerProvider.notifier).scanIfStale();
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final l = context.l10n;

    return Scaffold(
      body: shell,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            selectedIndex: shell.currentIndex,
            onDestinationSelected: (i) =>
                shell.goBranch(i, initialLocation: i == shell.currentIndex),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: l.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.library_music_outlined),
                selectedIcon: const Icon(Icons.library_music),
                label: l.navLibrary,
              ),
              NavigationDestination(
                icon: const Icon(Icons.queue_music_outlined),
                selectedIcon: const Icon(Icons.queue_music),
                label: l.navPlaylists,
              ),
              NavigationDestination(
                icon: const Icon(Icons.search),
                selectedIcon: const Icon(Icons.search),
                label: l.navSearch,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/router/app_shell.dart';
import 'package:noctune/features/home/presentation/home_page.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/library/presentation/library_page.dart';
import 'package:noctune/features/library/presentation/song_list_page.dart';
import 'package:noctune/features/player/presentation/now_playing_page.dart';
import 'package:noctune/features/playlists/presentation/playlists_page.dart';
import 'package:noctune/features/search/presentation/search_page.dart';
import 'package:noctune/features/settings/presentation/settings_page.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (c, s) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (c, s) => const LibraryPage(),
                routes: [
                  GoRoute(
                    path: AppRoutes.libraryDetail,
                    builder: (context, state) =>
                        SongListPage(args: state.extra! as SongListArgs),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.lists,
                builder: (c, s) => const PlaylistsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (c, s) => const SearchPage(),
              ),
            ],
          ),
        ],
      ),
      // Pantallas a pantalla completa: cubren el shell
      GoRoute(
        path: AppRoutes.playing,
        parentNavigatorKey: _rootKey,
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const NowPlayingPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );
            return SlideTransition(
              position: Tween(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            );
          },
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
});

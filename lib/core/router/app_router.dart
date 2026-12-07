import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/router/app_shell.dart';
import 'package:noctune/features/home/presentation/home_page.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/library/presentation/library_page.dart';
import 'package:noctune/features/library/presentation/song_list_page.dart';
import 'package:noctune/features/player/presentation/equalizer_page.dart';
import 'package:noctune/features/player/presentation/now_playing_page.dart';
import 'package:noctune/features/playlists/presentation/playlist_detail_page.dart';
import 'package:noctune/features/playlists/presentation/playlists_page.dart';
import 'package:noctune/features/search/presentation/search_page.dart';
import 'package:noctune/features/settings/presentation/excluded_folders_page.dart';
import 'package:noctune/features/settings/presentation/settings_page.dart';

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Lista de canciones (álbum, artista, carpeta, favoritos, historial) dentro de
/// la pestaña actual, para que el Mini Player y la barra sigan visibles.
GoRoute _detail() => GoRoute(
  path: AppRoutes.detail,
  builder: (context, state) => SongListPage(args: state.extra! as SongListArgs),
);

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
                routes: [_detail()],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (c, s) => const LibraryPage(),
                routes: [_detail()],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.lists,
                builder: (c, s) => const PlaylistsPage(),
                routes: [
                  _detail(),
                  GoRoute(
                    path: AppRoutes.playlist,
                    builder: (context, state) => PlaylistDetailPage(
                      id: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (c, s) => const SearchPage(),
                routes: [_detail()],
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
        path: AppRoutes.equalizer,
        parentNavigatorKey: _rootKey,
        builder: (c, s) => const EqualizerPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        parentNavigatorKey: _rootKey,
        builder: (context, state) => const SettingsPage(),
        routes: [
          GoRoute(
            path: AppRoutes.excluded,
            parentNavigatorKey: _rootKey,
            builder: (context, state) => const ExcludedFoldersPage(),
          ),
        ],
      ),
    ],
  );
});

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/audio/player_providers.dart';
import 'package:noctune/core/database/daos/songs_dao.dart';
import 'package:noctune/core/l10n/l10n_x.dart';
import 'package:noctune/core/router/app_routes.dart';
import 'package:noctune/core/theme/tokens.dart';
import 'package:noctune/core/widgets/covert_art.dart';
import 'package:noctune/features/library/application/library_providers.dart';
import 'package:noctune/features/library/presentation/song_tile.dart';
import 'package:noctune/features/search/application/search_providers.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  int _filter = 0; // 0 todo, 1 canciones, 2 álbumes, 3 artistas

  void _onChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = v.trim());
    });
    setState(() {}); // refresca el botón de borrar
  }

  void _clear() {
    _debounce?.cancel();
    _controller.clear();
    setState(() => _query = '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    final filters = [l.filterAll, l.tabSongs, l.tabAlbums, l.tabArtists];

    return Scaffold(
      appBar: AppBar(title: Text(l.searchTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.searchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l.clear,
                        icon: const Icon(Icons.close),
                        onPressed: _clear,
                      ),
                filled: true,
                fillColor: t.surface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(filters[i]),
                selected: _filter == i,
                showCheckmark: false,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _filter == i
                      ? Theme.of(context).colorScheme.onPrimary
                      : null,
                ),
                onSelected: (_) => setState(() => _filter = i),
              ),
            ),
          ),
          Expanded(child: _results(context)),
        ],
      ),
    );
  }

  Widget _results(BuildContext context) {
    final l = context.l10n;
    final t = context.tokens;
    if (_query.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search, size: 48, color: t.muted),
            const SizedBox(height: 12),
            Text(l.searchEmptyState, style: TextStyle(color: t.muted)),
          ],
        ),
      );
    }

    final results = ref.watch(searchResultsProvider(_query));
    final service = ref.read(playerServiceProvider);
    final tag = ref.watch(sequenceStateProvider).value?.currentSource?.tag;
    final currentId = tag is MediaItem ? tag.id : null;

    final songs = (_filter == 0 || _filter == 1)
        ? results.songs.take(_filter == 1 ? 100 : 15).toList()
        : const <dynamic>[];
    final albums = (_filter == 0 || _filter == 2)
        ? results.albums.take(_filter == 2 ? 100 : 12).toList()
        : const <AlbumRow>[];
    final artists = (_filter == 0 || _filter == 3)
        ? results.artists.take(_filter == 3 ? 100 : 6).toList()
        : const <ArtistRow>[];

    if (songs.isEmpty && albums.isEmpty && artists.isEmpty) {
      return Center(
        child: Text(l.noResults, style: TextStyle(color: t.muted)),
      );
    }

    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
      ),
    );

    Widget albumTile(AlbumRow a) => InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => context.push(
        AppRoutes.toSearchDetail(),
        extra: SongListArgs(
          SongListKind.album,
          a.title,
          a.title ?? l.unknownAlbum,
        ),
      ),
      child: SizedBox(
        width: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CoverArt(path: a.artworkPath, size: 120, radius: 18),
            const SizedBox(height: 8),
            Text(
              a.title ?? l.unknownAlbum,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Text(
              a.artist ?? l.songCount(a.songCount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: t.muted),
            ),
          ],
        ),
      ),
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        if (songs.isNotEmpty) ...[
          header(l.tabSongs),
          for (var i = 0; i < songs.length; i++)
            SongTile(
              song: songs[i],
              current: songs[i].id.toString() == currentId,
              onTap: () => service.loadSongs(results.songs, startIndex: i),
            ),
        ],
        if (albums.isNotEmpty) ...[
          header(l.tabAlbums),
          if (_filter == 2)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 14,
                runSpacing: 16,
                children: [for (final a in albums) albumTile(a)],
              ),
            )
          else
            SizedBox(
              height: 176,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: albums.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, i) => albumTile(albums[i]),
              ),
            ),
        ],
        if (artists.isNotEmpty) ...[
          header(l.tabArtists),
          for (final a in artists)
            ListTile(
              leading: CircleAvatar(
                backgroundColor: t.surface2,
                child: Text((a.name ?? '?').characters.first.toUpperCase()),
              ),
              title: Text(
                a.name ?? l.unknownArtist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                l.songCount(a.songCount),
                style: TextStyle(color: t.muted),
              ),
              onTap: () => context.push(
                AppRoutes.toSearchDetail(),
                extra: SongListArgs(
                  SongListKind.artist,
                  a.name,
                  a.name ?? l.unknownArtist,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

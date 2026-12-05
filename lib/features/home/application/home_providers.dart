import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/app_database.dart';
import 'package:noctune/core/database/database_providers.dart';

/// Últimas canciones distintas escuchadas
final recentSongsProvider = StreamProvider<List<Song>>(
  (ref) => ref.watch(historyDaoProvider).watchRecent(limit: 60).map((list) {
    final seen = <int>{};
    return [
      for (final s in list)
        if (seen.add(s.id)) s,
    ].take(12).toList();
  }),
);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/database/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final songsDaoProvider = Provider(
  (ref) => ref.watch(databaseProvider).songsDao,
);
final playlistsDaoProvider = Provider(
  (ref) => ref.watch(databaseProvider).playlistsDao,
);
final favoritesDaoProvider = Provider(
  (ref) => ref.watch(databaseProvider).favoritesDao,
);
final queueDaoProvider = Provider(
  (ref) => ref.watch(databaseProvider).queueDao,
);
final historyDaoProvider = Provider(
  (ref) => ref.watch(databaseProvider).historyDao,
);

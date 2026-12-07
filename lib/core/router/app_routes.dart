abstract class AppRoutes {
  static const String home = '/home';
  static const String library = '/library';
  static const String lists = '/lists';
  static const String search = '/search';

  static const String detail = 'detail';
  static const String playlist = 'playlist/:id';
  static const String excluded = 'excluded';

  static const String equalizer = '/equalizer';
  static const String playing = '/playing';
  static const String settings = '/settings';

  static String toLibraryDetail() => '$library/$detail';
  static String toHomeDetail() => '$home/$detail';
  static String toListsDetail() => '$lists/$detail';
  static String toListsPlaylist(int id) =>
      '$lists/${playlist.replaceAll(':id', id.toString())}';
  static String toSearchDetail() => '$search/$detail';
  static String toSettingsExcluded() => '$settings/$excluded';
}

abstract class AppRoutes {
  static const String home = '/home';
  static const String library = '/library';
  static const String lists = '/lists';
  static const String search = '/search';

  static const String libraryDetail = 'detail';

  static const String playing = '/playing';
  static const String settings = '/settings';

  static String toLibraryDetail() => '$library/$libraryDetail';
}

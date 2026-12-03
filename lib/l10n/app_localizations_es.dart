// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get navHome => 'Inicio';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navPlaylists => 'Listas';

  @override
  String get navSearch => 'Buscar';

  @override
  String get homeTitle => 'Tu música';

  @override
  String get homePlaceholder =>
      'Aquí irán Continuar escuchando y los accesos rápidos';

  @override
  String get settingsTooltip => 'Ajustes';

  @override
  String get libraryTitle => 'Biblioteca';

  @override
  String get tabSongs => 'Canciones';

  @override
  String get tabAlbums => 'Álbumes';

  @override
  String get tabArtists => 'Artistas';

  @override
  String get tabFolders => 'Carpetas';

  @override
  String get addMusic => 'Añadir música';

  @override
  String get libraryEmpty => 'Toca + para añadir canciones';

  @override
  String get comingSoon => 'Próximamente';

  @override
  String get playlistsTitle => 'Listas';

  @override
  String get playlistsPlaceholder => 'Próximamente: playlists y favoritos';

  @override
  String get searchTitle => 'Buscar';

  @override
  String get searchPlaceholder => 'Próximamente: búsqueda en tu biblioteca';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAppearance => 'APARIENCIA';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsAccent => 'COLOR DE ACENTO';

  @override
  String get accentColorLabel => 'Color de acento';

  @override
  String get settingsLanguage => 'IDIOMA';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get play => 'Reproducir';

  @override
  String get pause => 'Pausar';

  @override
  String get next => 'Siguiente';

  @override
  String get previous => 'Anterior';

  @override
  String get shuffle => 'Aleatorio';

  @override
  String get repeat => 'Repetir';

  @override
  String get minimize => 'Minimizar';

  @override
  String get nowPlayingLabel => 'REPRODUCIENDO';

  @override
  String get nothingPlaying => 'Nada en reproducción';

  @override
  String get playingNow => 'Reproduciendo';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canciones',
      one: '1 canción',
      zero: 'Sin canciones',
    );
    return '$_temp0';
  }
}

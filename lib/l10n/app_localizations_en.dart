// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navLibrary => 'Library';

  @override
  String get navPlaylists => 'Playlists';

  @override
  String get navSearch => 'Search';

  @override
  String get homeTitle => 'Your music';

  @override
  String get homePlaceholder =>
      'Continue listening and quick access will go here';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get libraryTitle => 'Library';

  @override
  String get tabSongs => 'Songs';

  @override
  String get tabAlbums => 'Albums';

  @override
  String get tabArtists => 'Artists';

  @override
  String get tabFolders => 'Folders';

  @override
  String get addMusic => 'Add music';

  @override
  String get libraryEmpty => 'Tap + to add songs';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get playlistsTitle => 'Playlists';

  @override
  String get playlistsPlaceholder => 'Coming soon: playlists and favorites';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchPlaceholder => 'Coming soon: search your library';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'APPEARANCE';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsAccent => 'ACCENT COLOR';

  @override
  String get accentColorLabel => 'Accent color';

  @override
  String get settingsLanguage => 'LANGUAGE';

  @override
  String get languageSystem => 'System';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get repeat => 'Repeat';

  @override
  String get minimize => 'Minimize';

  @override
  String get nowPlayingLabel => 'NOW PLAYING';

  @override
  String get nothingPlaying => 'Nothing playing';

  @override
  String get playingNow => 'Playing';

  @override
  String songCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count songs',
      one: '1 song',
      zero: 'No songs',
    );
    return '$_temp0';
  }
}

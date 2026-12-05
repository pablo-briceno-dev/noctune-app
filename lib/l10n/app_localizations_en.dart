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
  String get libraryEmpty => 'Tap ↻ to scan your music';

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

  @override
  String get unknownArtist => 'Unknown artist';

  @override
  String get unknownAlbum => 'Unknown album';

  @override
  String get scanLibrary => 'Scan library';

  @override
  String get scanWalking => 'Looking for files…';

  @override
  String scanProgress(int done, int total) {
    return 'Reading $done of $total';
  }

  @override
  String get scanPermission => 'Noctune needs permission to read your music';

  @override
  String get scanFailed => 'Could not scan the library';

  @override
  String get retry => 'Retry';

  @override
  String get openAppSettings => 'Open settings';

  @override
  String get playAll => 'Play all';

  @override
  String get settingsPlayback => 'PLAYBACK';

  @override
  String get visualizerTitle => 'Wave visualizer';

  @override
  String get visualizerSubtitle =>
      'Shows waves that move with the music. Android requires the microphone permission to read Noctune\'s audio; it does not record your voice or send anything.';

  @override
  String get visualizerDenied =>
      'The visualizer can\'t be enabled without that permission';

  @override
  String get settingsLibrary => 'LIBRARY';

  @override
  String get musicFolders => 'Music folders';

  @override
  String get addFolder => 'Add folder';

  @override
  String get removeFolder => 'Remove folder';

  @override
  String get rescan => 'Scan now';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get historyTitle => 'Recent';

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get newPlaylist => 'New playlist';

  @override
  String get playlistName => 'Playlist name';

  @override
  String get create => 'Create';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get rename => 'Rename';

  @override
  String get delete => 'Delete';

  @override
  String get deletePlaylistTitle => 'Delete this playlist?';

  @override
  String get deletePlaylistBody => 'Songs stay in your library.';

  @override
  String get addToPlaylist => 'Add to a playlist';

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get removeFromPlaylist => 'Remove from this playlist';

  @override
  String addedToPlaylist(String name) {
    return 'Added to “$name”';
  }

  @override
  String get noPlaylists => 'No playlists yet';

  @override
  String get emptyFavorites => 'Tap the heart on a song to save it here';

  @override
  String get emptyHistory => 'Songs you listen to will appear here';

  @override
  String get emptyPlaylist => 'This playlist is empty';

  @override
  String get more => 'More options';

  @override
  String get folderNotReadable =>
      'That folder can\'t be read. Pick one from internal storage or the SD card.';

  @override
  String get queueTitle => 'Queue';

  @override
  String get queueEmpty => 'The queue is empty';

  @override
  String get removeFromQueue => 'Remove from queue';

  @override
  String get queueShuffleNote =>
      'With shuffle on, the real play order is shown and can\'t be reordered';

  @override
  String get playNext => 'Play next';

  @override
  String get addToQueue => 'Add to queue';

  @override
  String get playNextSnack => 'Will play next';

  @override
  String get addedToQueueSnack => 'Added to the queue';

  @override
  String get searchHint => 'Search songs, albums or artists';

  @override
  String get searchEmptyState => 'Type to search your library';

  @override
  String get noResults => 'No results';

  @override
  String get clear => 'Clear';

  @override
  String get filterAll => 'All';

  @override
  String get equalizerTitle => 'Equalizer';

  @override
  String get equalizerUnsupported =>
      'The equalizer is only available on Android for now';

  @override
  String get equalizerNeedsAudio => 'Play a song to set up the equalizer';

  @override
  String get eqFlat => 'Flat';

  @override
  String get eqBass => 'Bass boost';

  @override
  String get eqTreble => 'Treble';

  @override
  String get eqVocal => 'Vocal';

  @override
  String get eqRock => 'Rock';

  @override
  String get eqPop => 'Pop';

  @override
  String get eqJazz => 'Jazz';

  @override
  String get eqClassical => 'Classical';

  @override
  String get eqCustom => 'Custom';
}

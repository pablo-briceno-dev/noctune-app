import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navLibrary.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca'**
  String get navLibrary;

  /// No description provided for @navPlaylists.
  ///
  /// In es, this message translates to:
  /// **'Listas'**
  String get navPlaylists;

  /// No description provided for @navSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get navSearch;

  /// No description provided for @homeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu música'**
  String get homeTitle;

  /// No description provided for @homePlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Aquí irán Continuar escuchando y los accesos rápidos'**
  String get homePlaceholder;

  /// No description provided for @settingsTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTooltip;

  /// No description provided for @libraryTitle.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca'**
  String get libraryTitle;

  /// No description provided for @tabSongs.
  ///
  /// In es, this message translates to:
  /// **'Canciones'**
  String get tabSongs;

  /// No description provided for @tabAlbums.
  ///
  /// In es, this message translates to:
  /// **'Álbumes'**
  String get tabAlbums;

  /// No description provided for @tabArtists.
  ///
  /// In es, this message translates to:
  /// **'Artistas'**
  String get tabArtists;

  /// No description provided for @tabFolders.
  ///
  /// In es, this message translates to:
  /// **'Carpetas'**
  String get tabFolders;

  /// No description provided for @addMusic.
  ///
  /// In es, this message translates to:
  /// **'Añadir música'**
  String get addMusic;

  /// No description provided for @libraryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Toca ↻ para escanear tu música'**
  String get libraryEmpty;

  /// No description provided for @comingSoon.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get comingSoon;

  /// No description provided for @playlistsTitle.
  ///
  /// In es, this message translates to:
  /// **'Listas'**
  String get playlistsTitle;

  /// No description provided for @playlistsPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Próximamente: playlists y favoritos'**
  String get playlistsPlaceholder;

  /// No description provided for @searchTitle.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get searchTitle;

  /// No description provided for @searchPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Próximamente: búsqueda en tu biblioteca'**
  String get searchPlaceholder;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In es, this message translates to:
  /// **'APARIENCIA'**
  String get settingsAppearance;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @settingsAccent.
  ///
  /// In es, this message translates to:
  /// **'COLOR DE ACENTO'**
  String get settingsAccent;

  /// No description provided for @accentColorLabel.
  ///
  /// In es, this message translates to:
  /// **'Color de acento'**
  String get accentColorLabel;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'IDIOMA'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get languageSystem;

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @play.
  ///
  /// In es, this message translates to:
  /// **'Reproducir'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get pause;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get previous;

  /// No description provided for @shuffle.
  ///
  /// In es, this message translates to:
  /// **'Aleatorio'**
  String get shuffle;

  /// No description provided for @repeat.
  ///
  /// In es, this message translates to:
  /// **'Repetir'**
  String get repeat;

  /// No description provided for @minimize.
  ///
  /// In es, this message translates to:
  /// **'Minimizar'**
  String get minimize;

  /// No description provided for @nowPlayingLabel.
  ///
  /// In es, this message translates to:
  /// **'REPRODUCIENDO'**
  String get nowPlayingLabel;

  /// No description provided for @nothingPlaying.
  ///
  /// In es, this message translates to:
  /// **'Nada en reproducción'**
  String get nothingPlaying;

  /// No description provided for @playingNow.
  ///
  /// In es, this message translates to:
  /// **'Reproduciendo'**
  String get playingNow;

  /// No description provided for @songCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin canciones} =1{1 canción} other{{count} canciones}}'**
  String songCount(int count);

  /// No description provided for @unknownArtist.
  ///
  /// In es, this message translates to:
  /// **'Artista desconocido'**
  String get unknownArtist;

  /// No description provided for @unknownAlbum.
  ///
  /// In es, this message translates to:
  /// **'Álbum desconocido'**
  String get unknownAlbum;

  /// No description provided for @scanLibrary.
  ///
  /// In es, this message translates to:
  /// **'Escanear biblioteca'**
  String get scanLibrary;

  /// No description provided for @scanWalking.
  ///
  /// In es, this message translates to:
  /// **'Buscando archivos…'**
  String get scanWalking;

  /// No description provided for @scanProgress.
  ///
  /// In es, this message translates to:
  /// **'Leyendo {done} de {total}'**
  String scanProgress(int done, int total);

  /// No description provided for @scanPermission.
  ///
  /// In es, this message translates to:
  /// **'Noctune necesita permiso para leer tu música'**
  String get scanPermission;

  /// No description provided for @scanFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo escanear la biblioteca'**
  String get scanFailed;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @openAppSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get openAppSettings;

  /// No description provided for @playAll.
  ///
  /// In es, this message translates to:
  /// **'Reproducir todo'**
  String get playAll;

  /// No description provided for @settingsPlayback.
  ///
  /// In es, this message translates to:
  /// **'REPRODUCCIÓN'**
  String get settingsPlayback;

  /// No description provided for @visualizerTitle.
  ///
  /// In es, this message translates to:
  /// **'Visualizador de ondas'**
  String get visualizerTitle;

  /// No description provided for @visualizerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Muestra ondas que se mueven con la música. Android exige el permiso de micrófono para leer el audio de Noctune; no graba tu voz ni envía nada.'**
  String get visualizerSubtitle;

  /// No description provided for @visualizerDenied.
  ///
  /// In es, this message translates to:
  /// **'Sin ese permiso no se puede activar el visualizador'**
  String get visualizerDenied;

  /// No description provided for @settingsLibrary.
  ///
  /// In es, this message translates to:
  /// **'BIBLIOTECA'**
  String get settingsLibrary;

  /// No description provided for @musicFolders.
  ///
  /// In es, this message translates to:
  /// **'Carpetas de música'**
  String get musicFolders;

  /// No description provided for @addFolder.
  ///
  /// In es, this message translates to:
  /// **'Añadir carpeta'**
  String get addFolder;

  /// No description provided for @removeFolder.
  ///
  /// In es, this message translates to:
  /// **'Quitar carpeta'**
  String get removeFolder;

  /// No description provided for @rescan.
  ///
  /// In es, this message translates to:
  /// **'Escanear ahora'**
  String get rescan;

  /// No description provided for @favoritesTitle.
  ///
  /// In es, this message translates to:
  /// **'Favoritos'**
  String get favoritesTitle;

  /// No description provided for @historyTitle.
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get historyTitle;

  /// No description provided for @recentlyPlayed.
  ///
  /// In es, this message translates to:
  /// **'Escuchadas recientemente'**
  String get recentlyPlayed;

  /// No description provided for @newPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Nueva lista'**
  String get newPlaylist;

  /// No description provided for @playlistName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la lista'**
  String get playlistName;

  /// No description provided for @create.
  ///
  /// In es, this message translates to:
  /// **'Crear'**
  String get create;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @rename.
  ///
  /// In es, this message translates to:
  /// **'Renombrar'**
  String get rename;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @deletePlaylistTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar esta lista?'**
  String get deletePlaylistTitle;

  /// No description provided for @deletePlaylistBody.
  ///
  /// In es, this message translates to:
  /// **'Las canciones no se borran de tu biblioteca.'**
  String get deletePlaylistBody;

  /// No description provided for @addToPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Añadir a una lista'**
  String get addToPlaylist;

  /// No description provided for @addToFavorites.
  ///
  /// In es, this message translates to:
  /// **'Añadir a favoritos'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritos'**
  String get removeFromFavorites;

  /// No description provided for @removeFromPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Quitar de esta lista'**
  String get removeFromPlaylist;

  /// No description provided for @addedToPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Añadida a «{name}»'**
  String addedToPlaylist(String name);

  /// No description provided for @noPlaylists.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes listas'**
  String get noPlaylists;

  /// No description provided for @emptyFavorites.
  ///
  /// In es, this message translates to:
  /// **'Toca el corazón en una canción para guardarla aquí'**
  String get emptyFavorites;

  /// No description provided for @emptyHistory.
  ///
  /// In es, this message translates to:
  /// **'Aquí aparecerán las canciones que escuches'**
  String get emptyHistory;

  /// No description provided for @emptyPlaylist.
  ///
  /// In es, this message translates to:
  /// **'Esta lista está vacía'**
  String get emptyPlaylist;

  /// No description provided for @more.
  ///
  /// In es, this message translates to:
  /// **'Más opciones'**
  String get more;

  /// No description provided for @folderNotReadable.
  ///
  /// In es, this message translates to:
  /// **'No se puede leer esa carpeta. Elige una del almacenamiento interno o de la tarjeta SD.'**
  String get folderNotReadable;

  /// No description provided for @queueTitle.
  ///
  /// In es, this message translates to:
  /// **'Cola'**
  String get queueTitle;

  /// No description provided for @queueEmpty.
  ///
  /// In es, this message translates to:
  /// **'La cola está vacía'**
  String get queueEmpty;

  /// No description provided for @removeFromQueue.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la cola'**
  String get removeFromQueue;

  /// No description provided for @queueShuffleNote.
  ///
  /// In es, this message translates to:
  /// **'Con aleatorio activo se muestra el orden real y no se puede reordenar'**
  String get queueShuffleNote;

  /// No description provided for @playNext.
  ///
  /// In es, this message translates to:
  /// **'Reproducir a continuación'**
  String get playNext;

  /// No description provided for @addToQueue.
  ///
  /// In es, this message translates to:
  /// **'Añadir a la cola'**
  String get addToQueue;

  /// No description provided for @playNextSnack.
  ///
  /// In es, this message translates to:
  /// **'Se reproducirá a continuación'**
  String get playNextSnack;

  /// No description provided for @addedToQueueSnack.
  ///
  /// In es, this message translates to:
  /// **'Añadida a la cola'**
  String get addedToQueueSnack;

  /// No description provided for @searchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar canciones, álbumes o artistas'**
  String get searchHint;

  /// No description provided for @searchEmptyState.
  ///
  /// In es, this message translates to:
  /// **'Escribe para buscar en tu biblioteca'**
  String get searchEmptyState;

  /// No description provided for @noResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get noResults;

  /// No description provided for @clear.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get clear;

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get filterAll;

  /// No description provided for @equalizerTitle.
  ///
  /// In es, this message translates to:
  /// **'Ecualizador'**
  String get equalizerTitle;

  /// No description provided for @equalizerUnsupported.
  ///
  /// In es, this message translates to:
  /// **'El ecualizador solo está disponible en Android por ahora'**
  String get equalizerUnsupported;

  /// No description provided for @equalizerNeedsAudio.
  ///
  /// In es, this message translates to:
  /// **'Reproduce una canción para configurar el ecualizador'**
  String get equalizerNeedsAudio;

  /// No description provided for @eqFlat.
  ///
  /// In es, this message translates to:
  /// **'Plano'**
  String get eqFlat;

  /// No description provided for @eqBass.
  ///
  /// In es, this message translates to:
  /// **'Graves'**
  String get eqBass;

  /// No description provided for @eqTreble.
  ///
  /// In es, this message translates to:
  /// **'Agudos'**
  String get eqTreble;

  /// No description provided for @eqVocal.
  ///
  /// In es, this message translates to:
  /// **'Voz'**
  String get eqVocal;

  /// No description provided for @eqRock.
  ///
  /// In es, this message translates to:
  /// **'Rock'**
  String get eqRock;

  /// No description provided for @eqPop.
  ///
  /// In es, this message translates to:
  /// **'Pop'**
  String get eqPop;

  /// No description provided for @eqJazz.
  ///
  /// In es, this message translates to:
  /// **'Jazz'**
  String get eqJazz;

  /// No description provided for @eqClassical.
  ///
  /// In es, this message translates to:
  /// **'Clásica'**
  String get eqClassical;

  /// No description provided for @eqCustom.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get eqCustom;

  /// No description provided for @sectionAppearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get sectionAppearance;

  /// No description provided for @sectionPlayback.
  ///
  /// In es, this message translates to:
  /// **'Reproducción'**
  String get sectionPlayback;

  /// No description provided for @sectionLibrary.
  ///
  /// In es, this message translates to:
  /// **'Biblioteca'**
  String get sectionLibrary;

  /// No description provided for @sectionAbout.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get sectionAbout;

  /// No description provided for @themeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get themeLabel;

  /// No description provided for @languageLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// No description provided for @scanAllTitle.
  ///
  /// In es, this message translates to:
  /// **'Escanear todo el dispositivo'**
  String get scanAllTitle;

  /// No description provided for @scanAllOn.
  ///
  /// In es, this message translates to:
  /// **'Busca en todas las carpetas, incluidas las tarjetas SD'**
  String get scanAllOn;

  /// No description provided for @scanAllOff.
  ///
  /// In es, this message translates to:
  /// **'Solo busca en las carpetas que elijas'**
  String get scanAllOff;

  /// No description provided for @minDurationTitle.
  ///
  /// In es, this message translates to:
  /// **'Duración mínima'**
  String get minDurationTitle;

  /// No description provided for @minDurationSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ignora audios más cortos, como notas de voz y audios de redes sociales'**
  String get minDurationSubtitle;

  /// No description provided for @durationOff.
  ///
  /// In es, this message translates to:
  /// **'Sin límite'**
  String get durationOff;

  /// No description provided for @durationSeconds.
  ///
  /// In es, this message translates to:
  /// **'{seconds} s'**
  String durationSeconds(int seconds);

  /// No description provided for @ignoreAppFoldersTitle.
  ///
  /// In es, this message translates to:
  /// **'Ignorar carpetas de mensajería'**
  String get ignoreAppFoldersTitle;

  /// No description provided for @ignoreAppFoldersSubtitle.
  ///
  /// In es, this message translates to:
  /// **'WhatsApp, Telegram, Signal, Instagram y similares, además de tonos y grabaciones del sistema'**
  String get ignoreAppFoldersSubtitle;

  /// No description provided for @excludedFoldersTitle.
  ///
  /// In es, this message translates to:
  /// **'Carpetas excluidas'**
  String get excludedFoldersTitle;

  /// No description provided for @excludedCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Ninguna} =1{1 carpeta} other{{count} carpetas}}'**
  String excludedCount(int count);

  /// No description provided for @excludedFoldersHelp.
  ///
  /// In es, this message translates to:
  /// **'Estas carpetas y sus subcarpetas se ignoran al escanear'**
  String get excludedFoldersHelp;

  /// No description provided for @excludedEmpty.
  ///
  /// In es, this message translates to:
  /// **'No has excluido ninguna carpeta'**
  String get excludedEmpty;

  /// No description provided for @excludeFolder.
  ///
  /// In es, this message translates to:
  /// **'Excluir una carpeta'**
  String get excludeFolder;

  /// No description provided for @removeExclusion.
  ///
  /// In es, this message translates to:
  /// **'Dejar de excluir'**
  String get removeExclusion;

  /// No description provided for @fullRescan.
  ///
  /// In es, this message translates to:
  /// **'Reescaneo completo'**
  String get fullRescan;

  /// No description provided for @fullRescanSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a leer todos los archivos'**
  String get fullRescanSubtitle;

  /// No description provided for @aboutTagline.
  ///
  /// In es, this message translates to:
  /// **'Reproductor de música local, sin anuncios ni conexión'**
  String get aboutTagline;

  /// No description provided for @sortTitle.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get sortTitle;

  /// No description provided for @sortByTitle.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get sortByTitle;

  /// No description provided for @sortByArtist.
  ///
  /// In es, this message translates to:
  /// **'Artista'**
  String get sortByArtist;

  /// No description provided for @sortByAlbum.
  ///
  /// In es, this message translates to:
  /// **'Álbum'**
  String get sortByAlbum;

  /// No description provided for @sortByAdded.
  ///
  /// In es, this message translates to:
  /// **'Fecha de añadido'**
  String get sortByAdded;

  /// No description provided for @sortByDuration.
  ///
  /// In es, this message translates to:
  /// **'Duración'**
  String get sortByDuration;

  /// No description provided for @sortAddedHint.
  ///
  /// In es, this message translates to:
  /// **'Según la fecha del archivo: cuándo se copió, descargó o modificó'**
  String get sortAddedHint;

  /// No description provided for @sortAZ.
  ///
  /// In es, this message translates to:
  /// **'A → Z'**
  String get sortAZ;

  /// No description provided for @sortZA.
  ///
  /// In es, this message translates to:
  /// **'Z → A'**
  String get sortZA;

  /// No description provided for @sortOldest.
  ///
  /// In es, this message translates to:
  /// **'Más antiguas'**
  String get sortOldest;

  /// No description provided for @sortNewest.
  ///
  /// In es, this message translates to:
  /// **'Más recientes'**
  String get sortNewest;

  /// No description provided for @sortShortest.
  ///
  /// In es, this message translates to:
  /// **'Más cortas'**
  String get sortShortest;

  /// No description provided for @sortLongest.
  ///
  /// In es, this message translates to:
  /// **'Más largas'**
  String get sortLongest;

  /// No description provided for @playLabel.
  ///
  /// In es, this message translates to:
  /// **'Reproducir'**
  String get playLabel;

  /// No description provided for @shuffleAll.
  ///
  /// In es, this message translates to:
  /// **'Mezclar'**
  String get shuffleAll;

  /// No description provided for @speedTitle.
  ///
  /// In es, this message translates to:
  /// **'Velocidad de reproducción'**
  String get speedTitle;

  /// No description provided for @speedReset.
  ///
  /// In es, this message translates to:
  /// **'Volver a velocidad normal'**
  String get speedReset;

  /// No description provided for @sleepTimerTitle.
  ///
  /// In es, this message translates to:
  /// **'Temporizador de apagado'**
  String get sleepTimerTitle;

  /// No description provided for @sleepTimerShort.
  ///
  /// In es, this message translates to:
  /// **'Temporizador'**
  String get sleepTimerShort;

  /// No description provided for @sleepMinutes.
  ///
  /// In es, this message translates to:
  /// **'{minutes} minutos'**
  String sleepMinutes(int minutes);

  /// No description provided for @sleepEndOfTrack.
  ///
  /// In es, this message translates to:
  /// **'Al terminar la canción'**
  String get sleepEndOfTrack;

  /// No description provided for @sleepEndOfTrackShort.
  ///
  /// In es, this message translates to:
  /// **'Fin de canción'**
  String get sleepEndOfTrackShort;

  /// No description provided for @sleepRemaining.
  ///
  /// In es, this message translates to:
  /// **'Se detendrá en {time}'**
  String sleepRemaining(String time);

  /// No description provided for @sleepEndOfTrackActive.
  ///
  /// In es, this message translates to:
  /// **'Se detendrá al terminar la canción'**
  String get sleepEndOfTrackActive;

  /// No description provided for @sleepCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get sleepCancel;

  /// No description provided for @keepPlayingTitle.
  ///
  /// In es, this message translates to:
  /// **'Seguir sonando al cerrar la app'**
  String get keepPlayingTitle;

  /// No description provided for @keepPlayingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Desactivado: al deslizar Noctune fuera de las apps recientes, la música se detiene y la app se cierra por completo'**
  String get keepPlayingSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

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
  String get libraryEmpty => 'Toca ↻ para escanear tu música';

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

  @override
  String get unknownArtist => 'Artista desconocido';

  @override
  String get unknownAlbum => 'Álbum desconocido';

  @override
  String get scanLibrary => 'Escanear biblioteca';

  @override
  String get scanWalking => 'Buscando archivos…';

  @override
  String scanProgress(int done, int total) {
    return 'Leyendo $done de $total';
  }

  @override
  String get scanPermission => 'Noctune necesita permiso para leer tu música';

  @override
  String get scanFailed => 'No se pudo escanear la biblioteca';

  @override
  String get retry => 'Reintentar';

  @override
  String get openAppSettings => 'Abrir ajustes';

  @override
  String get playAll => 'Reproducir todo';

  @override
  String get settingsPlayback => 'REPRODUCCIÓN';

  @override
  String get visualizerTitle => 'Visualizador de ondas';

  @override
  String get visualizerSubtitle =>
      'Muestra ondas que se mueven con la música. Android exige el permiso de micrófono para leer el audio de Noctune; no graba tu voz ni envía nada.';

  @override
  String get visualizerDenied =>
      'Sin ese permiso no se puede activar el visualizador';

  @override
  String get settingsLibrary => 'BIBLIOTECA';

  @override
  String get musicFolders => 'Carpetas de música';

  @override
  String get addFolder => 'Añadir carpeta';

  @override
  String get removeFolder => 'Quitar carpeta';

  @override
  String get rescan => 'Escanear ahora';

  @override
  String get favoritesTitle => 'Favoritos';

  @override
  String get historyTitle => 'Recientes';

  @override
  String get recentlyPlayed => 'Escuchadas recientemente';

  @override
  String get newPlaylist => 'Nueva lista';

  @override
  String get playlistName => 'Nombre de la lista';

  @override
  String get create => 'Crear';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get rename => 'Renombrar';

  @override
  String get delete => 'Eliminar';

  @override
  String get deletePlaylistTitle => '¿Eliminar esta lista?';

  @override
  String get deletePlaylistBody =>
      'Las canciones no se borran de tu biblioteca.';

  @override
  String get addToPlaylist => 'Añadir a una lista';

  @override
  String get addToFavorites => 'Añadir a favoritos';

  @override
  String get removeFromFavorites => 'Quitar de favoritos';

  @override
  String get removeFromPlaylist => 'Quitar de esta lista';

  @override
  String addedToPlaylist(String name) {
    return 'Añadida a «$name»';
  }

  @override
  String get noPlaylists => 'Aún no tienes listas';

  @override
  String get emptyFavorites =>
      'Toca el corazón en una canción para guardarla aquí';

  @override
  String get emptyHistory => 'Aquí aparecerán las canciones que escuches';

  @override
  String get emptyPlaylist => 'Esta lista está vacía';

  @override
  String get more => 'Más opciones';

  @override
  String get folderNotReadable =>
      'No se puede leer esa carpeta. Elige una del almacenamiento interno o de la tarjeta SD.';

  @override
  String get queueTitle => 'Cola';

  @override
  String get queueEmpty => 'La cola está vacía';

  @override
  String get removeFromQueue => 'Quitar de la cola';

  @override
  String get queueShuffleNote =>
      'Con aleatorio activo se muestra el orden real y no se puede reordenar';

  @override
  String get playNext => 'Reproducir a continuación';

  @override
  String get addToQueue => 'Añadir a la cola';

  @override
  String get playNextSnack => 'Se reproducirá a continuación';

  @override
  String get addedToQueueSnack => 'Añadida a la cola';

  @override
  String get searchHint => 'Buscar canciones, álbumes o artistas';

  @override
  String get searchEmptyState => 'Escribe para buscar en tu biblioteca';

  @override
  String get noResults => 'Sin resultados';

  @override
  String get clear => 'Borrar';

  @override
  String get filterAll => 'Todo';

  @override
  String get equalizerTitle => 'Ecualizador';

  @override
  String get equalizerUnsupported =>
      'El ecualizador solo está disponible en Android por ahora';

  @override
  String get equalizerNeedsAudio =>
      'Reproduce una canción para configurar el ecualizador';

  @override
  String get eqFlat => 'Plano';

  @override
  String get eqBass => 'Graves';

  @override
  String get eqTreble => 'Agudos';

  @override
  String get eqVocal => 'Voz';

  @override
  String get eqRock => 'Rock';

  @override
  String get eqPop => 'Pop';

  @override
  String get eqJazz => 'Jazz';

  @override
  String get eqClassical => 'Clásica';

  @override
  String get eqCustom => 'Personalizado';

  @override
  String get sectionAppearance => 'Apariencia';

  @override
  String get sectionPlayback => 'Reproducción';

  @override
  String get sectionLibrary => 'Biblioteca';

  @override
  String get sectionAbout => 'Acerca de';

  @override
  String get themeLabel => 'Tema';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get scanAllTitle => 'Escanear todo el dispositivo';

  @override
  String get scanAllOn =>
      'Busca en todas las carpetas, incluidas las tarjetas SD';

  @override
  String get scanAllOff => 'Solo busca en las carpetas que elijas';

  @override
  String get minDurationTitle => 'Duración mínima';

  @override
  String get minDurationSubtitle =>
      'Ignora audios más cortos, como notas de voz y audios de redes sociales';

  @override
  String get durationOff => 'Sin límite';

  @override
  String durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get ignoreAppFoldersTitle => 'Ignorar carpetas de mensajería';

  @override
  String get ignoreAppFoldersSubtitle =>
      'WhatsApp, Telegram, Signal, Instagram y similares, además de tonos y grabaciones del sistema';

  @override
  String get excludedFoldersTitle => 'Carpetas excluidas';

  @override
  String excludedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count carpetas',
      one: '1 carpeta',
      zero: 'Ninguna',
    );
    return '$_temp0';
  }

  @override
  String get excludedFoldersHelp =>
      'Estas carpetas y sus subcarpetas se ignoran al escanear';

  @override
  String get excludedEmpty => 'No has excluido ninguna carpeta';

  @override
  String get excludeFolder => 'Excluir una carpeta';

  @override
  String get removeExclusion => 'Dejar de excluir';

  @override
  String get fullRescan => 'Reescaneo completo';

  @override
  String get fullRescanSubtitle => 'Vuelve a leer todos los archivos';

  @override
  String get aboutTagline =>
      'Reproductor de música local, sin anuncios ni conexión';

  @override
  String get sortTitle => 'Ordenar';

  @override
  String get sortByTitle => 'Título';

  @override
  String get sortByArtist => 'Artista';

  @override
  String get sortByAlbum => 'Álbum';

  @override
  String get sortByAdded => 'Fecha de añadido';

  @override
  String get sortByDuration => 'Duración';

  @override
  String get sortAddedHint =>
      'Según la fecha del archivo: cuándo se copió, descargó o modificó';

  @override
  String get sortAZ => 'A → Z';

  @override
  String get sortZA => 'Z → A';

  @override
  String get sortOldest => 'Más antiguas';

  @override
  String get sortNewest => 'Más recientes';

  @override
  String get sortShortest => 'Más cortas';

  @override
  String get sortLongest => 'Más largas';

  @override
  String get playLabel => 'Reproducir';

  @override
  String get shuffleAll => 'Mezclar';

  @override
  String get speedTitle => 'Velocidad de reproducción';

  @override
  String get speedReset => 'Volver a velocidad normal';

  @override
  String get sleepTimerTitle => 'Temporizador de apagado';

  @override
  String get sleepTimerShort => 'Temporizador';

  @override
  String sleepMinutes(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get sleepEndOfTrack => 'Al terminar la canción';

  @override
  String get sleepEndOfTrackShort => 'Fin de canción';

  @override
  String sleepRemaining(String time) {
    return 'Se detendrá en $time';
  }

  @override
  String get sleepEndOfTrackActive => 'Se detendrá al terminar la canción';

  @override
  String get sleepCancel => 'Cancelar';

  @override
  String get keepPlayingTitle => 'Seguir sonando al cerrar la app';

  @override
  String get keepPlayingSubtitle =>
      'Desactivado: al deslizar Noctune fuera de las apps recientes, la música se detiene y la app se cierra por completo';
}

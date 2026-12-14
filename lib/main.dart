import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/core/theme/theme_providers.dart';
import 'package:noctune/noctune_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'pablobricenodev.noctune.audio',
    androidNotificationChannelName: 'Noctune',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'drawable/ic_stat_noctune',
  );

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
      child: const NoctuneApp(),
    ),
  );
}

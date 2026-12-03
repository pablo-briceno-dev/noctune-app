import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:noctune/ui/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'pablobricenodev.noctune.audio',
    androidNotificationChannelName: 'Noctune',
    androidNotificationOngoing: true,
  );
  runApp(const NoctuneApp());
}

class NoctuneApp extends StatelessWidget {
  const NoctuneApp({super.key});

  static const coral = Color(0xFFFF7A59);
  static const bg = Color(0xFF0F1020);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Noctune',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: coral,
          onPrimary: bg,
          surface: Color(0xFF1A1B33),
        ),
        sliderTheme: const SliderThemeData(trackHeight: 3),
      ),
      home: const HomePage(),
    );
  }
}


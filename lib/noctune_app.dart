import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/router/app_router.dart';
import 'package:noctune/core/theme/app_theme.dart';
import 'package:noctune/core/theme/theme_providers.dart';

class NoctuneApp extends ConsumerWidget {
  const NoctuneApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeSettings = ref.watch(themeSettingsProvider);

    return MaterialApp.router(
      title: 'Noctune',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      themeMode: themeSettings.mode,
      theme: AppTheme.light(themeSettings.accent),
      darkTheme: AppTheme.dark(themeSettings.accent),
    );
  }
}

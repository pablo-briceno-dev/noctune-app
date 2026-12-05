import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/l10n/locale_provider.dart';
import 'package:noctune/core/router/app_router.dart';
import 'package:noctune/core/theme/app_theme.dart';
import 'package:noctune/core/theme/theme_providers.dart';
import 'package:noctune/l10n/app_localizations.dart';

class NoctuneApp extends ConsumerWidget {
  const NoctuneApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeSettings = ref.watch(themeSettingsProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Noctune',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      themeMode: themeSettings.mode,
      theme: AppTheme.light(themeSettings.accent),
      darkTheme: AppTheme.dark(themeSettings.accent),
      locale: ref.watch(localeProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

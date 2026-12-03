import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noctune/core/theme/theme_providers.dart';

class LocaleNotifier extends Notifier<Locale?> {
  static const _key = 'locale';

  @override
  Locale? build() {
    final code = ref.watch(sharedPrefsProvider).getString(_key);
    return code == null ? null : Locale(code);
  }

  void set(Locale? locale) {
    state = locale;
    final prefs = ref.read(sharedPrefsProvider);
    if (locale == null) {
      prefs.remove(_key);
    } else {
      prefs.setString(_key, locale.languageCode);
    }
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale?>(
  LocaleNotifier.new,
);

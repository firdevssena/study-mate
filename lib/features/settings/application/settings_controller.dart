import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../core/providers.dart';
import '../../timer/domain/pomodoro.dart';

class AppSettings {
  const AppSettings({
    required this.timer,
    required this.themeMode,
    required this.locale,
    required this.selectedThemeId,
  });

  final TimerConfig timer;
  final ThemeMode themeMode;

  /// null = follow the device language.
  final Locale? locale;

  /// null until the user picks a theme in onboarding.
  final String? selectedThemeId;
}

class SettingsController extends Notifier<AppSettings> {
  static const _focus = 'timer.focus',
      _short = 'timer.short',
      _long = 'timer.long',
      _every = 'timer.every',
      _mode = 'ui.themeMode',
      _locale = 'ui.locale',
      _theme = 'game.themeId';

  @override
  AppSettings build() {
    final p = ref.watch(sharedPreferencesProvider);
    const d = TimerConfig();
    final localeCode = p.getString(_locale);
    return AppSettings(
      timer: d.copyWith(
        focusMinutes: p.getInt(_focus),
        shortBreakMinutes: p.getInt(_short),
        longBreakMinutes: p.getInt(_long),
        longBreakEvery: p.getInt(_every),
      ),
      themeMode: ThemeMode.values.asNameMap()[p.getString(_mode)] ??
          ThemeMode.system,
      locale: localeCode == null ? null : Locale(localeCode),
      selectedThemeId: p.getString(_theme),
    );
  }

  Future<void> setTimer(TimerConfig c) async {
    final p = ref.read(sharedPreferencesProvider);
    await p.setInt(_focus, c.focusMinutes);
    await p.setInt(_short, c.shortBreakMinutes);
    await p.setInt(_long, c.longBreakMinutes);
    await p.setInt(_every, c.longBreakEvery);
    ref.invalidateSelf();
  }

  Future<void> setThemeMode(ThemeMode m) async {
    await ref.read(sharedPreferencesProvider).setString(_mode, m.name);
    ref.invalidateSelf();
  }

  Future<void> setLocale(Locale? l) async {
    final p = ref.read(sharedPreferencesProvider);
    l == null ? await p.remove(_locale) : await p.setString(_locale, l.languageCode);
    ref.invalidateSelf();
  }

  Future<void> selectTheme(String themeId) async {
    await ref.read(sharedPreferencesProvider).setString(_theme, themeId);
    ref.invalidateSelf();
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

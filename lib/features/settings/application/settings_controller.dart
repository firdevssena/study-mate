import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../core/app_theme.dart';
import '../../../core/providers.dart';
import '../../timer/domain/pomodoro.dart';

class AppSettings {
  const AppSettings({
    required this.timer,
    required this.themeMode,
    required this.locale,
    required this.selectedThemeId,
    this.reduceMotion = false,
    this.ambientSound = false,
    this.realSeasons = true,
    this.palette = AppPalette.sage,
    this.focusFullscreen = true,
    this.strictMode = false,
    this.strictGraceSeconds = 15,
  });

  /// Focus sessions open the full-screen focus mode.
  final bool focusFullscreen;

  /// Leaving the app during focus (longer than [strictGraceSeconds]) ends
  /// the session as given up; on Android the app is also pinned.
  final bool strictMode;
  final int strictGraceSeconds;

  static const strictGraceChoices = [5, 15, 30];

  /// The accent colour theme.
  final AppPalette palette;

  final TimerConfig timer;
  final ThemeMode themeMode;

  /// null = follow the device language.
  final Locale? locale;

  /// null until the user picks a theme in onboarding.
  final String? selectedThemeId;

  /// In-app switch that turns world animations off (the system's
  /// "reduce motion" setting does the same).
  final bool reduceMotion;

  /// Looping world ambience (space hum, water). Off by default.
  final bool ambientSound;

  /// The orchard follows the calendar's season (blossom, fruit, autumn
  /// leaves, snow).
  final bool realSeasons;
}

class SettingsController extends Notifier<AppSettings> {
  static const _focus = 'timer.focus',
      _short = 'timer.short',
      _long = 'timer.long',
      _every = 'timer.every',
      _mode = 'ui.themeMode',
      _locale = 'ui.locale',
      _theme = 'game.themeId',
      _reduceMotion = 'ui.reduceMotion',
      _ambient = 'ui.ambientSound',
      _seasons = 'ui.realSeasons',
      _palette = 'ui.palette',
      _fullscreen = 'focus.fullscreen',
      _strict = 'focus.strict',
      _grace = 'focus.strictGrace';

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
      themeMode:
          ThemeMode.values.asNameMap()[p.getString(_mode)] ?? ThemeMode.system,
      locale: localeCode == null ? null : Locale(localeCode),
      selectedThemeId: p.getString(_theme),
      // No longer user settings: the system's reduce-motion switch is
      // honoured on its own, and world sound comes from the focus sound.
      reduceMotion: false,
      ambientSound: false,
      realSeasons: true,
      palette:
          AppPalette.values.asNameMap()[p.getString(_palette)] ??
          AppPalette.sage,
      focusFullscreen: p.getBool(_fullscreen) ?? true,
      strictMode: p.getBool(_strict) ?? false,
      strictGraceSeconds: p.getInt(_grace) ?? 15,
    );
  }

  Future<void> setFocusFullscreen(bool v) async {
    await ref.read(sharedPreferencesProvider).setBool(_fullscreen, v);
    ref.invalidateSelf();
  }

  Future<void> setStrictMode(bool v) async {
    await ref.read(sharedPreferencesProvider).setBool(_strict, v);
    ref.invalidateSelf();
  }

  Future<void> setStrictGrace(int seconds) async {
    await ref.read(sharedPreferencesProvider).setInt(_grace, seconds);
    ref.invalidateSelf();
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

  Future<void> setPalette(AppPalette v) async {
    await ref.read(sharedPreferencesProvider).setString(_palette, v.name);
    ref.invalidateSelf();
  }

  Future<void> setLocale(Locale? l) async {
    final p = ref.read(sharedPreferencesProvider);
    l == null
        ? await p.remove(_locale)
        : await p.setString(_locale, l.languageCode);
    ref.invalidateSelf();
  }

  Future<void> setReduceMotion(bool v) async {
    await ref.read(sharedPreferencesProvider).setBool(_reduceMotion, v);
    ref.invalidateSelf();
  }

  Future<void> setAmbientSound(bool v) async {
    await ref.read(sharedPreferencesProvider).setBool(_ambient, v);
    ref.invalidateSelf();
  }

  Future<void> setRealSeasons(bool v) async {
    await ref.read(sharedPreferencesProvider).setBool(_seasons, v);
    ref.invalidateSelf();
  }

  Future<void> selectTheme(String themeId) async {
    await ref.read(sharedPreferencesProvider).setString(_theme, themeId);
    ref.invalidateSelf();
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

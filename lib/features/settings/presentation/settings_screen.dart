import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../avatar/application/character_controller.dart';
import '../../avatar/presentation/character_view.dart';
import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../timer/domain/pomodoro.dart';
import '../application/settings_controller.dart';
import '../../progress/application/progress_service.dart';
import '../../world/domain/world_scene.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    final t = s.timer;

    Widget stepper(
      String label,
      String value,
      int current,
      int min,
      int max,
      int step,
      TimerConfig Function(int) apply,
    ) => ListTile(
      title: Text(label),
      subtitle: Text(value),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: '−',
            onPressed: current - step < min
                ? null
                : () => c.setTimer(apply(current - step)),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          IconButton(
            tooltip: '+',
            onPressed: current + step > max
                ? null
                : () => c.setTimer(apply(current + step)),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l.tabSettings)),
      body: ListView(
        // Room for the translucent tab bar drawn over the body.
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + 16,
        ),
        children: [
          _Header(l.settingsTimer),
          stepper(
            l.focusMinutes,
            l.minutesShort(t.focusMinutes),
            t.focusMinutes,
            5,
            120,
            5,
            (v) => t.copyWith(focusMinutes: v),
          ),
          stepper(
            l.shortBreakMinutes,
            l.minutesShort(t.shortBreakMinutes),
            t.shortBreakMinutes,
            1,
            30,
            1,
            (v) => t.copyWith(shortBreakMinutes: v),
          ),
          stepper(
            l.longBreakMinutes,
            l.minutesShort(t.longBreakMinutes),
            t.longBreakMinutes,
            5,
            60,
            5,
            (v) => t.copyWith(longBreakMinutes: v),
          ),
          stepper(
            l.longBreakEvery,
            l.sessionsCount(t.longBreakEvery),
            t.longBreakEvery,
            2,
            8,
            1,
            (v) => t.copyWith(longBreakEvery: v),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              l.settingsAppliesNext,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          _Header(l.settingsFocusMode),
          SwitchListTile(
            secondary: const Icon(Icons.fullscreen_rounded),
            title: Text(l.focusFullscreen),
            subtitle: Text(l.focusFullscreenBody),
            value: s.focusFullscreen,
            onChanged: c.setFocusFullscreen,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.lock_clock_rounded),
            title: Text(l.strictMode),
            subtitle: Text(l.strictModeBody),
            value: s.strictMode,
            onChanged: c.setStrictMode,
          ),
          if (s.strictMode)
            ListTile(
              contentPadding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
              title: Text(l.strictGrace),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SegmentedButton<int>(
                  segments: [
                    for (final g in AppSettings.strictGraceChoices)
                      ButtonSegment(value: g, label: Text(l.strictGraceValue(g))),
                  ],
                  selected: {s.strictGraceSeconds},
                  onSelectionChanged: (v) => c.setStrictGrace(v.first),
                ),
              ),
            ),
          _Header(l.myCharacter),
          const _CharacterTile(),
          _Header(l.settingsAppearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l.themeLight),
                ),
                ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => c.setThemeMode(v.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              l.colorTheme,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          _PalettePicker(selected: s.palette, onSelected: c.setPalette),
          SwitchListTile(
            title: Text(l.reduceMotion),
            subtitle: Text(l.reduceMotionBody),
            value: s.reduceMotion,
            onChanged: c.setReduceMotion,
          ),
          SwitchListTile(
            title: Text(l.ambientSound),
            subtitle: Text(l.ambientSoundBody),
            value: s.ambientSound,
            onChanged: c.setAmbientSound,
          ),
          SwitchListTile(
            title: Text(l.realSeasons),
            subtitle: Text(l.realSeasonsBody),
            value: s.realSeasons,
            onChanged: c.setRealSeasons,
          ),
          if (kDebugMode) const _PreviewSwitch(),
          _Header(l.settingsLanguage),
          ListTile(
            leading: const Icon(Icons.language_rounded),
            title: Text(
              s.locale == null
                  ? l.languageSystem
                  : languageNames[s.locale!.languageCode] ??
                        s.locale!.languageCode,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              isScrollControlled: true,
              builder: (ctx) => DraggableScrollableSheet(
                expand: false,
                initialChildSize: 0.7,
                builder: (ctx, scroll) => ListView(
                  controller: scroll,
                  children: [
                    for (final code in [null, ...languageNames.keys])
                      ListTile(
                        title: Text(
                          code == null ? l.languageSystem : languageNames[code]!,
                        ),
                        trailing: s.locale?.languageCode == code
                            ? Icon(
                                Icons.check,
                                color: Theme.of(ctx).colorScheme.primary,
                              )
                            : null,
                        selected: s.locale?.languageCode == code,
                        onTap: () {
                          c.setLocale(code == null ? null : Locale(code));
                          Navigator.pop(ctx);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

/// Debug-only: shows every level of every world as built.
class _PreviewSwitch extends ConsumerStatefulWidget {
  const _PreviewSwitch();
  @override
  ConsumerState<_PreviewSwitch> createState() => _PreviewSwitchState();
}

class _PreviewSwitchState extends ConsumerState<_PreviewSwitch> {
  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: const Text('Önizleme modu (geliştirici)'),
    subtitle: const Text('Tüm dünyalarda her seviyeyi açık göster'),
    value: WorldSceneRules.previewAll,
    onChanged: (v) {
      setState(() => WorldSceneRules.previewAll = v);
      ref.invalidate(progressProvider);
      ref.invalidate(worldSnapshotProvider);
    },
  );
}

/// Round swatches, one per colour theme, each split light | dark.
class _PalettePicker extends StatelessWidget {
  const _PalettePicker({required this.selected, required this.onSelected});
  final AppPalette selected;
  final ValueChanged<AppPalette> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    String name(AppPalette p) => switch (p) {
      AppPalette.sage => l.paletteSage,
      AppPalette.lavender => l.paletteLavender,
      AppPalette.ocean => l.paletteOcean,
      AppPalette.rose => l.paletteRose,
      AppPalette.amber => l.paletteAmber,
    };
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final p in AppPalette.values)
            Semantics(
              button: true,
              selected: p == selected,
              label: name(p),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onSelected(p),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 52,
                        height: 52,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: p == selected
                                ? t.colorScheme.onSurface
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              stops: const [0, 0.5, 0.5, 1],
                              colors: [
                                p.paper,
                                p.primary,
                                p.night,
                                p.primaryLight,
                              ],
                            ),
                            border: Border.all(
                              color: Colors.black.withValues(alpha: 0.08),
                            ),
                          ),
                          child: p == selected
                              ? const Icon(
                                  Icons.check,
                                  color: Colors.white,
                                  size: 22,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(name(p), style: t.textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CharacterTile extends ConsumerWidget {
  const _CharacterTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = ref.watch(characterProvider);
    return ListTile(
      leading: ClipOval(
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: CharacterPortrait(c, size: 48, headshot: true),
        ),
      ),
      title: Text(l.editCharacter),
      subtitle: Text(l.editCharacterBody),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/character'),
    );
  }
}

/// Every language the app ships, each named in itself.
const languageNames = {
  'en': 'English',
  'tr': 'Türkçe',
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
  'it': 'Italiano',
  'pt': 'Português',
  'ru': 'Русский',
  'ar': 'العربية',
  'hi': 'हिन्दी',
  'ja': '日本語',
  'ko': '한국어',
  'zh': '简体中文',
  'id': 'Bahasa Indonesia',
};

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

    Widget stepper(String label, String value, int current, int min, int max,
            int step, TimerConfig Function(int) apply) =>
        ListTile(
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
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + 16),
        children: [
          _Header(l.settingsTimer),
          stepper(l.focusMinutes, l.minutesShort(t.focusMinutes),
              t.focusMinutes, 5, 120, 5, (v) => t.copyWith(focusMinutes: v)),
          stepper(l.shortBreakMinutes, l.minutesShort(t.shortBreakMinutes),
              t.shortBreakMinutes, 1, 30, 1,
              (v) => t.copyWith(shortBreakMinutes: v)),
          stepper(l.longBreakMinutes, l.minutesShort(t.longBreakMinutes),
              t.longBreakMinutes, 5, 60, 5,
              (v) => t.copyWith(longBreakMinutes: v)),
          stepper(l.longBreakEvery, l.sessionsCount(t.longBreakEvery),
              t.longBreakEvery, 2, 8, 1, (v) => t.copyWith(longBreakEvery: v)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(l.settingsAppliesNext,
                style: Theme.of(context).textTheme.bodySmall),
          ),
          _Header(l.settingsAppearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.system, label: Text(l.themeSystem)),
                ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
                ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => c.setThemeMode(v.first),
            ),
          ),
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
          for (final (code, label) in [
            (null, l.languageSystem),
            ('tr', 'Türkçe'),
            ('en', 'English'),
          ])
            ListTile(
              title: Text(label),
              trailing: s.locale?.languageCode == code
                  ? Icon(Icons.check,
                      color: Theme.of(context).colorScheme.primary)
                  : null,
              selected: s.locale?.languageCode == code,
              onTap: () => c.setLocale(code == null ? null : Locale(code)),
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
        child: Text(text,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(color: Theme.of(context).colorScheme.primary)),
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

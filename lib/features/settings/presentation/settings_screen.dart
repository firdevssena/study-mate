import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../avatar/application/character_controller.dart';
import '../../avatar/presentation/character_view.dart';
import '../../../core/ads.dart';
import '../../../core/app_theme.dart';
import '../../../core/l10n_x.dart';
import '../../timer/domain/pomodoro.dart';
import '../application/settings_controller.dart';
import 'sound_credits.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final s = ref.watch(settingsProvider);
    final c = ref.read(settingsProvider.notifier);
    final t = s.timer;

    Widget stepper(
      IconData icon,
      Color color,
      String label,
      String value,
      int current,
      int min,
      int max,
      int step,
      TimerConfig Function(int) apply,
    ) => _TimerRow(
      icon: icon,
      color: color,
      label: label,
      value: value,
      onMinus: current - step < min
          ? null
          : () => c.setTimer(apply(current - step)),
      onPlus: current + step > max
          ? null
          : () => c.setTimer(apply(current + step)),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant
                      .withValues(alpha: 0.5),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  stepper(
                    Icons.local_fire_department_rounded,
                    Theme.of(context).colorScheme.primary,
                    l.focusMinutes,
                    l.minutesShort(t.focusMinutes),
                    t.focusMinutes,
                    5,
                    120,
                    5,
                    (v) => t.copyWith(focusMinutes: v),
                  ),
                  stepper(
                    Icons.coffee_rounded,
                    const Color(0xFF3FA796),
                    l.shortBreakMinutes,
                    l.minutesShort(t.shortBreakMinutes),
                    t.shortBreakMinutes,
                    1,
                    30,
                    1,
                    (v) => t.copyWith(shortBreakMinutes: v),
                  ),
                  stepper(
                    Icons.self_improvement_rounded,
                    AppColors.terracotta,
                    l.longBreakMinutes,
                    l.minutesShort(t.longBreakMinutes),
                    t.longBreakMinutes,
                    5,
                    60,
                    5,
                    (v) => t.copyWith(longBreakMinutes: v),
                  ),
                  stepper(
                    Icons.repeat_rounded,
                    const Color(0xFFE0A030),
                    l.longBreakEvery,
                    l.sessionsCount(t.longBreakEvery),
                    t.longBreakEvery,
                    2,
                    8,
                    1,
                    (v) => t.copyWith(longBreakEvery: v),
                  ),
                ],
              ),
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
                      ButtonSegment(
                        value: g,
                        label: Text(l.strictGraceValue(g)),
                      ),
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
              useRootNavigator: true,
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
                          code == null
                              ? l.languageSystem
                              : languageNames[code]!,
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
          _Header(l.settingsAbout),
          for (final (icon, label, path) in [
            (Icons.privacy_tip_outlined, l.privacyPolicy, 'privacy'),
            (Icons.gavel_rounded, l.termsOfUse, 'terms'),
            (Icons.help_outline_rounded, l.supportPage, 'support'),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              trailing: const Icon(Icons.open_in_new_rounded, size: 20),
              onTap: () => launchUrl(
                Uri.parse('https://studymate-focus-app.web.app/$path'),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ListTile(
            leading: const Icon(Icons.music_note_rounded),
            title: Text(l.soundCredits),
            onTap: () => showSoundCredits(context),
          ),
          FutureBuilder<bool>(
            future: Ads.privacyOptionsRequired(),
            builder: (context, snap) => snap.data == true
                ? ListTile(
                    leading: const Icon(Icons.ads_click_rounded),
                    title: Text(l.adPrivacy),
                    onTap: Ads.showPrivacyOptions,
                  )
                : const SizedBox.shrink(),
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
  'nl': 'Nederlands',
  'pl': 'Polski',
  'sv': 'Svenska',
};

/// One timer setting: a coloured badge, the name, the value large, and
/// round minus / plus buttons in the same colour.
class _TimerRow extends StatelessWidget {
  const _TimerRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });
  final IconData icon;
  final Color color;
  final String label, value;
  final VoidCallback? onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: t.textTheme.bodyMedium?.copyWith(
                    color: t.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, a) =>
                      ScaleTransition(scale: a, child: child),
                  child: Text(
                    value,
                    key: ValueKey(value),
                    style: t.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
          _RoundButton(
            icon: Icons.remove_rounded,
            color: color,
            onTap: onMinus,
          ),
          const SizedBox(width: 10),
          _RoundButton(
            icon: Icons.add_rounded,
            color: color,
            onTap: onPlus,
            filled: true,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.color,
    required this.onTap,
    this.filled = false,
  });
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    return Semantics(
      button: true,
      label: filled ? '+' : '−',
      child: Opacity(
        opacity: on ? 1 : 0.35,
        child: Material(
          color: filled ? color : color.withValues(alpha: 0.12),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: 38,
              child: Icon(icon, size: 22, color: filled ? Colors.white : color),
            ),
          ),
        ),
      ),
    );
  }
}

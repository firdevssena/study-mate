import 'core/widgets/launch_splash.dart';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;

import 'features/timer/application/focus_surfaces.dart';
import 'features/social/presentation/chat_screen.dart';
import 'features/social/presentation/leaderboard_screen.dart';
import 'features/social/presentation/visit_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'core/l10n_x.dart';
import 'core/widgets/floating_nav_bar.dart';
import 'core/widgets/polish.dart';
import 'features/timer/application/strict_mode.dart';
import 'features/avatar/presentation/character_screen.dart';
import 'features/social/presentation/social_events_host.dart';
import 'features/catalog/presentation/retired_theme_guard.dart';
import 'features/rooms/application/active_room.dart';
import 'features/rooms/presentation/flight_planner_screen.dart';
import 'features/rooms/presentation/room_screen.dart';
import 'features/rooms/presentation/together_screen.dart';
import 'features/onboarding/presentation/intro_screen.dart';
import 'features/onboarding/presentation/theme_picker_screen.dart';
import 'features/settings/application/settings_controller.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/stats/presentation/stats_screen.dart';
import 'features/timer/presentation/focus_screen.dart';
import 'features/world/application/ambient_sound.dart';
import 'features/world/presentation/tour/city_screen.dart';
import 'features/world/presentation/tour/passport_screen.dart';
import 'features/world/presentation/world_screen.dart';
import 'l10n/generated/app_localizations.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/focus',
    redirect: (context, state) {
      final hasTheme = ref.read(settingsProvider).selectedThemeId != null;
      final onOnboarding = state.matchedLocation.startsWith('/onboarding');
      if (!hasTheme && !onOnboarding) return '/onboarding';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const IntroScreen(),
        routes: [
          GoRoute(
            path: 'world',
            pageBuilder: (_, state) => fadeThroughPage(
              state,
              const ThemePickerScreen(isOnboarding: true),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/city/:id',
        builder: (_, state) => CityScreen(
          levelId: state.pathParameters['id']!,
          stamp: state.uri.queryParameters['stamp'] == '1',
        ),
      ),
      GoRoute(
        path: '/flight-plan',
        builder: (_, _) => const FlightPlannerScreen(),
      ),
      GoRoute(
        path: '/room/:code',
        builder: (_, state) => RoomScreen(code: state.pathParameters['code']!),
      ),
      GoRoute(path: '/passport', builder: (_, _) => const PassportScreen()),
      GoRoute(path: '/character', builder: (_, _) => const CharacterScreen()),
      GoRoute(
        path: '/leaderboard',
        builder: (_, _) => const LeaderboardScreen(),
      ),
      GoRoute(
        path: '/visit/:id',
        builder: (_, state) =>
            VisitScreen(friendId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/chat/:id',
        builder: (_, state) =>
            ChatScreen(friendId: state.pathParameters['id']!),
      ),
      // Opened from the focus screen: renovating, building, other worlds.
      GoRoute(
        path: '/world',
        builder: (_, state) =>
            WorldScreen(
              edit: state.uri.queryParameters['edit'] == '1',
              view: state.uri.queryParameters['view'],
            ),
      ),
      GoRoute(
        path: '/themes',
        builder: (_, _) => const ThemePickerScreen(isOnboarding: false),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/focus', builder: (_, _) => const FocusScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/together',
                builder: (_, _) => const TogetherScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class StudyMateApp extends ConsumerWidget {
  const StudyMateApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    AppPalette.current = settings.palette;
    return MaterialApp.router(
      onGenerateTitle: (c) => c.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(settings.palette),
      darkTheme: AppTheme.dark(settings.palette),
      themeMode: settings.themeMode,
      // tool/store_shots.sh can force a language for store screenshots
      // (--dart-define=SHOT_LOCALE=en); normal builds use the setting.
      locale: const String.fromEnvironment('SHOT_LOCALE').isEmpty
          ? settings.locale
          : Locale(const String.fromEnvironment('SHOT_LOCALE')),
      supportedLocales: AppLocalizations.supportedLocales,
      // Material/Cupertino now live in their own packages; the generated
      // AppLocalizations.localizationsDelegates still points at the old ones.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          LaunchSplash(child: child ?? const SizedBox()),
    );
  }
}

class _HomeShell extends StatelessWidget {
  const _HomeShell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      // Worlds run behind a translucent tab bar.
      extendBody: true,
      body: RetiredThemeGuard(
        child: SocialEventsHost(
          child: StrictModeGuard(
            child: FocusSurfacesHost(
              child: AmbientSoundHost(
                child: RoomResumeHost(
                  child: FadeOnChange(switchKey: shell.currentIndex, child: shell),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: FloatingNavBar(
        selectedIndex: shell.currentIndex,
        onSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        items: [
          FloatingNavItem(
            icon: Icons.timer_outlined,
            selectedIcon: Icons.timer_rounded,
            label: l.tabFocus,
          ),
          FloatingNavItem(
            icon: Icons.groups_outlined,
            selectedIcon: Icons.groups_rounded,
            label: l.tabTogether,
          ),
          FloatingNavItem(
            icon: Icons.insights_outlined,
            selectedIcon: Icons.insights_rounded,
            label: l.tabStats,
          ),
          FloatingNavItem(
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings_rounded,
            label: l.tabSettings,
          ),
        ],
      ),
    );
  }
}

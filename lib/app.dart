import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'core/l10n_x.dart';
import 'features/catalog/presentation/retired_theme_guard.dart';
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
      final onOnboarding = state.matchedLocation == '/onboarding';
      if (!hasTheme && !onOnboarding) return '/onboarding';
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (_, _) => const ThemePickerScreen(isOnboarding: true),
      ),
      GoRoute(
        path: '/city/:id',
        builder: (_, state) => CityScreen(
          levelId: state.pathParameters['id']!,
          stamp: state.uri.queryParameters['stamp'] == '1',
        ),
      ),
      GoRoute(path: '/passport', builder: (_, _) => const PassportScreen()),
      GoRoute(
        path: '/themes',
        builder: (_, _) => const ThemePickerScreen(isOnboarding: false),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _HomeShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/focus', builder: (_, _) => const FocusScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/world', builder: (_, _) => const WorldScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/stats', builder: (_, _) => const StatsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/settings', builder: (_, _) => const SettingsScreen()),
          ]),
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
    return MaterialApp.router(
      onGenerateTitle: (c) => c.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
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
      body: RetiredThemeGuard(child: AmbientSoundHost(child: shell)),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.86),
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.timer_outlined),
              selectedIcon: const Icon(Icons.timer),
              label: l.tabFocus),
          NavigationDestination(
              icon: const Icon(Icons.park_outlined),
              selectedIcon: const Icon(Icons.park),
              label: l.tabWorld),
          NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights),
              label: l.tabStats),
          NavigationDestination(
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l.tabSettings),
        ],
      ),
    );
  }
}

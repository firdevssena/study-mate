import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../settings/application/settings_controller.dart';

class ThemePickerScreen extends ConsumerStatefulWidget {
  const ThemePickerScreen({super.key, required this.isOnboarding});
  final bool isOnboarding;

  @override
  ConsumerState<ThemePickerScreen> createState() => _ThemePickerScreenState();
}

class _ThemePickerScreenState extends ConsumerState<ThemePickerScreen> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider);
    final current = ref.watch(settingsProvider).selectedThemeId;
    final picked = _picked ?? current;

    return Scaffold(
      appBar: widget.isOnboarding ? null : AppBar(title: Text(l.changeTheme)),
      body: SafeArea(
        child: catalog.when(
          loading: () => Center(child: Text(l.loading)),
          error: (_, _) => Center(child: Text(l.errorGeneric)),
          data: (c) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.isOnboarding)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.chooseThemeTitle,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(l.chooseThemeBody),
                    ],
                  ),
                ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    for (final t in c.visibleThemes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              width: 2,
                              color: picked == t.id
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.transparent,
                            ),
                          ),
                          child: ListTile(
                            minVerticalPadding: 16,
                            selected: picked == t.id,
                            leading: Text(
                              t.emoji,
                              style: const TextStyle(fontSize: 36),
                            ),
                            title: Text(
                              t.name.of(context.lang),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(t.description.of(context.lang)),
                            trailing: picked == t.id
                                ? const Icon(Icons.check_circle)
                                : null,
                            onTap: () => setState(() => _picked = t.id),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: picked == null
                      ? null
                      : () async {
                          await ref
                              .read(settingsProvider.notifier)
                              .selectTheme(picked);
                          if (!context.mounted) return;
                          widget.isOnboarding
                              ? context.go('/focus')
                              : context.pop();
                        },
                  child: Text(l.continueBtn),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

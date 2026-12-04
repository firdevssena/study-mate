import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../settings/application/settings_controller.dart';
import '../data/catalog_repository.dart';

/// Moves a user whose selected world was retired (e.g. Seasons) to the
/// first offered world once, and tells them. Their progress records stay
/// in the database untouched; coins and minutes keep counting in stats.
class RetiredThemeGuard extends ConsumerStatefulWidget {
  const RetiredThemeGuard({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<RetiredThemeGuard> createState() => _RetiredThemeGuardState();
}

class _RetiredThemeGuardState extends ConsumerState<RetiredThemeGuard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    final catalog = await ref.read(catalogProvider.future);
    final selected = ref.read(settingsProvider).selectedThemeId;
    final next = catalog.replacementFor(selected);
    if (next == null || !mounted) return;
    await ref.read(settingsProvider.notifier).selectTheme(next);
    if (!mounted) return;
    final lang = context.lang;
    final oldName = catalog.themeById(selected!)?.name.of(lang) ?? selected;
    final newName = catalog.themeById(next)!.name.of(lang);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(context.l10n.themeRetired(oldName, newName)),
      duration: const Duration(seconds: 6),
    ));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

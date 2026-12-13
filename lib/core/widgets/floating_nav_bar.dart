import 'dart:ui' as ui;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

class FloatingNavItem {
  const FloatingNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
  final IconData icon, selectedIcon;
  final String label;
}

/// A floating, frosted-glass tab bar. The worlds stay visible around and
/// behind it; a glowing line slides to the selected tab.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const height = 68.0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 320);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottom > 0 ? bottom : 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.35 : 0.10),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            // Blur and lift the colours behind, like real frosted glass.
            filter: ui.ImageFilter.compose(
              outer: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              inner: const ui.ColorFilter.matrix([
                1.25, -0.15, -0.1, 0, 10, //
                -0.1, 1.2, -0.1, 0, 10,
                -0.1, -0.15, 1.25, 0, 10,
                0, 0, 0, 1, 0,
              ]),
            ),
            child: Container(
              height: height,
              decoration: BoxDecoration(
                // A thin tint with a sheen from the top edge.
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: dark
                      ? [
                          Colors.white.withValues(alpha: 0.12),
                          Colors.black.withValues(alpha: 0.28),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.42),
                          Colors.white.withValues(alpha: 0.18),
                        ],
                ),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: Colors.white.withValues(alpha: dark ? 0.14 : 0.55),
                ),
              ),
              padding: const EdgeInsets.all(6),
              child: LayoutBuilder(
                builder: (context, box) {
                  final slot = box.maxWidth / items.length;
                  return Stack(
                    children: [
                      // A soft glow behind the selected icon, sliding with it.
                      AnimatedPositioned(
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        left: slot * selectedIndex + slot / 2 - 26,
                        top: 2,
                        width: 52,
                        height: 34,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                cs.primary.withValues(
                                  alpha: dark ? 0.30 : 0.20,
                                ),
                                cs.primary.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // The sliding indicator line under the selected tab.
                      AnimatedPositioned(
                        duration: duration,
                        curve: Curves.easeOutBack,
                        left: slot * selectedIndex + slot / 2 - 14,
                        bottom: 1,
                        width: 28,
                        height: 4,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: LinearGradient(
                              colors: [
                                cs.primary,
                                Color.lerp(cs.primary, Colors.white, 0.35)!,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: cs.primary.withValues(alpha: 0.55),
                                blurRadius: 8,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (final (i, item) in items.indexed)
                            Expanded(
                              child: _Tab(
                                item: item,
                                selected: i == selectedIndex,
                                duration: duration,
                                index: i,
                                count: items.length,
                                onTap: () {
                                  if (i != selectedIndex) {
                                    HapticFeedback.selectionClick();
                                  }
                                  onSelected(i);
                                },
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.item,
    required this.selected,
    required this.duration,
    required this.index,
    required this.count,
    required this.onTap,
  });

  final FloatingNavItem item;
  final bool selected;
  final Duration duration;
  final int index, count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = selected ? cs.primary : cs.onSurface.withValues(alpha: 0.55);
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      // "Tab 2 of 4" for screen readers.
      hint: MaterialLocalizations.of(context)
          .tabLabel(tabIndex: index + 1, tabCount: count),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                duration: duration,
                curve: Curves.easeOutBack,
                scale: selected ? 1.15 : 1,
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: duration,
                style: TextStyle(
                  fontSize: 10.5,
                  letterSpacing: 0.2,
                  height: 1.1,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

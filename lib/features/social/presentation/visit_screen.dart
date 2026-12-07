import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../world/presentation/world_scene_view.dart';
import '../application/social_controller.dart';
import '../domain/friend_world.dart';
import 'social_widgets.dart';

void visitFriend(BuildContext context, String friendId) => context.push('/visit/$friendId');

/// A friend's world to walk around in (look, don't touch), with a heart
/// to leave behind.
class VisitScreen extends ConsumerStatefulWidget {
  const VisitScreen({super.key, required this.friendId});
  final String friendId;

  @override
  ConsumerState<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends ConsumerState<VisitScreen> with SingleTickerProviderStateMixin {
  late final _burst = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  late final _now = DateTime.now();

  @override
  void dispose() {
    _burst.dispose();
    super.dispose();
  }

  void _heart() {
    if (!ref.read(socialProvider.notifier).sendHeart(widget.friendId)) return;
    HapticFeedback.mediumImpact();
    _burst.forward(from: 0);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.heartSent), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final friend = ref.watch(socialProvider.select((s) => s.friend(widget.friendId)));
    final hearted = ref.watch(socialProvider.select((s) => s.hearted.contains(widget.friendId)));
    final catalog = ref.watch(catalogProvider).value;
    if (friend == null || catalog == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    final world = FriendWorld.of(friend, catalog);
    final hearts = world.hearts + (hearted ? 1 : 0);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(6),
          child: IconButton.filledTonal(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: WorldSceneView(
              key: ValueKey('visit-${friend.id}'),
              scene: world.scene(_now),
            ),
          ),
          // Hearts float up from the button.
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _burst,
                builder: (context, _) => _burst.isAnimating
                    ? CustomPaint(painter: _HeartBurst(_burst.value))
                    : const SizedBox.expand(),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 16,
            child: Material(
              color: t.colorScheme.surface.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(24),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(
                  children: [
                    FriendFace(friend: friend),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(friend.nickname,
                              style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          Text(
                            '${world.theme.emoji} ${world.theme.name.of(context.lang)} · ❤️ $hearts',
                            style: t.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: hearted ? null : _heart,
                      icon: Text(hearted ? '💖' : '❤️'),
                      label: Text(l.leaveHeart),
                    ),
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

class _HeartBurst extends CustomPainter {
  _HeartBurst(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(3);
    for (var i = 0; i < 14; i++) {
      final delay = rnd.nextDouble() * 0.3;
      final k = ((t - delay) / 0.7).clamp(0.0, 1.0);
      if (k <= 0 || k >= 1) continue;
      final x = size.width * (0.75 + (rnd.nextDouble() - 0.5) * 0.5) + math.sin(k * 6 + i) * 14;
      final y = size.height * (0.9 - k * 0.6);
      final tp = TextPainter(
        text: TextSpan(
          text: '❤️',
          style: TextStyle(fontSize: 18 + rnd.nextDouble() * 16, color: Colors.black.withValues(alpha: 1 - k)),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(x - tp.width / 2, y - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_HeartBurst old) => old.t != t;
}

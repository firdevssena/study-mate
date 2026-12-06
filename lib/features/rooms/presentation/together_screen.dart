import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../data/room_service.dart';

const myAvatar = 'char:female_adventurer';

/// The "Together" tab: open a café table, plan a group flight, or join a
/// friend with their invite code.
class TogetherScreen extends ConsumerStatefulWidget {
  const TogetherScreen({super.key});

  @override
  ConsumerState<TogetherScreen> createState() => _TogetherScreenState();
}

class _TogetherScreenState extends ConsumerState<TogetherScreen> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _openCafe() async {
    final l = context.l10n;
    final room = await ref
        .read(roomServiceProvider)
        .createCafe(nickname: l.you, avatar: myAvatar, title: l.myTable);
    if (mounted) context.push('/room/${room.code}');
  }

  Future<void> _join() async {
    final l = context.l10n;
    final room = await ref
        .read(roomServiceProvider)
        .join(_code.text, nickname: l.you, avatar: myAvatar);
    if (!mounted) return;
    if (room == null) {
      setState(() => _error = l.codeNotFound);
      return;
    }
    setState(() => _error = null);
    _code.clear();
    context.push('/room/${room.code}');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            120 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Text(
              l.togetherTitle,
              style: t.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(l.togetherSubtitle, style: t.textTheme.bodyMedium),
            const SizedBox(height: 20),
            _ModeCard(
              emoji: '☕',
              title: l.cafeCardTitle,
              body: l.cafeCardBody,
              action: l.openTable,
              colors: const [Color(0xFFE9D3B4), Color(0xFFC89B6D)],
              onTap: _openCafe,
            ),
            const SizedBox(height: 14),
            _ModeCard(
              emoji: '✈️',
              title: l.flightCardTitle,
              body: l.flightCardBody,
              action: l.createFlight,
              colors: const [Color(0xFFBFD8E6), Color(0xFF6F9FBF)],
              onTap: () => context.push('/flight-plan'),
            ),
            const SizedBox(height: 24),
            Text(l.joinWithCode, style: t.textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _code,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 7,
                    decoration: InputDecoration(
                      hintText: l.codeHint,
                      counterText: '',
                      errorText: _error,
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _join(),
                  ),
                ),
                const SizedBox(width: 10),
                FilledButton(onPressed: _join, child: Text(l.join)),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(l.demoNote, style: t.textTheme.bodySmall)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.emoji,
    required this.title,
    required this.body,
    required this.action,
    required this.colors,
    required this.onTap,
  });
  final String emoji, title, body, action;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 46)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: t.textTheme.titleLarge?.copyWith(
                        color: const Color(0xFF2E2A24),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: t.textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF2E2A24),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$action  →',
                      style: t.textTheme.labelLarge?.copyWith(
                        color: const Color(0xFF2E2A24),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

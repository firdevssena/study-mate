import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../avatar/application/character_controller.dart';
import '../../avatar/presentation/character_view.dart';
import '../../../core/l10n_x.dart';
import '../../social/presentation/social_widgets.dart';
import '../data/room_service.dart';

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
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const _RoomNameDialog(),
    );
    if (title == null || !mounted) return;
    final room = await ref
        .read(roomServiceProvider)
        .createCafe(
          nickname: l.you,
          avatar: ref.read(myAvatarProvider),
          title: title.trim().isEmpty ? l.myTable : title.trim(),
        );
    if (mounted) context.push('/room/${room.code}');
  }

  Future<void> _join() async {
    final l = context.l10n;
    final room = await ref
        .read(roomServiceProvider)
        .join(_code.text, nickname: l.you, avatar: ref.read(myAvatarProvider));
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    l.togetherTitle,
                    style: t.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const _MeButton(),
                const SizedBox(width: 8),
                const ActivityBell(),
              ],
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
            const FriendsSection(),
            const SizedBox(height: 20),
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

/// Name the café room: type anything or tap a suggestion.
class _RoomNameDialog extends StatefulWidget {
  const _RoomNameDialog();

  @override
  State<_RoomNameDialog> createState() => _RoomNameDialogState();
}

class _RoomNameDialogState extends State<_RoomNameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final presets = [
      ('📚', l.roomPresetReading),
      ('📝', l.roomPresetExam),
      ('💻', l.roomPresetCode),
      ('🗣️', l.roomPresetLanguage),
      ('🤫', l.roomPresetQuiet),
    ];
    return AlertDialog(
      title: Text(l.roomNameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 32,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l.roomNameHint,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (e, name) in presets)
                ChoiceChip(
                  label: Text('$e $name'),
                  selected: _name.text == name,
                  onSelected: (_) => setState(() {
                    _name.text = name;
                    _name.selection = TextSelection.collapsed(
                      offset: name.length,
                    );
                  }),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _name.text),
          child: Text(l.roomCreate),
        ),
      ],
    );
  }
}

/// My character's face; opens the dress-up screen.
class _MeButton extends ConsumerWidget {
  const _MeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(characterProvider);
    return Tooltip(
      message: context.l10n.myCharacter,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => context.push('/character'),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            border: Border.all(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: CharacterPortrait(c, size: 44, headshot: true),
        ),
      ),
    );
  }
}

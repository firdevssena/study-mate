import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n_x.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/social_controller.dart';
import '../domain/social.dart';
import 'social_widgets.dart';

/// What a message says, in the reader's language.
String messageText(AppLocalizations l, ChatMessage m) =>
    m.text ??
    switch (m.quick) {
      1 => l.quick1,
      2 => l.quick2,
      3 => l.quick3,
      4 => l.quick4,
      _ => null,
    } ??
    switch (m.reply) {
      1 => l.reply1,
      2 => l.reply2,
      3 => l.reply3,
      _ => l.reply4,
    };

/// A chat with one friend: bubbles and ready-made lines (no free text).
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.friendId});
  final String friendId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  late final SocialController _social;

  @override
  void initState() {
    super.initState();
    _social = ref.read(socialProvider.notifier);
    _social.openChat = widget.friendId;
    WidgetsBinding.instance.addPostFrameCallback((_) => _social.markChatRead(widget.friendId));
  }

  @override
  void dispose() {
    if (_social.openChat == widget.friendId) _social.openChat = null;
    super.dispose();
  }

  void _quick(int i) {
    HapticFeedback.selectionClick();
    _social.sendQuick(widget.friendId, i);
  }

  void _emoji(String e) {
    HapticFeedback.selectionClick();
    _social.sendEmoji(widget.friendId, e);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = Theme.of(context);
    final state = ref.watch(socialProvider);
    final f = state.friend(widget.friendId);
    if (f == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l.errorGeneric)),
      );
    }
    final chat = state.chatWith(f.id).reversed.toList();
    final status = switch (f.presence) {
      _ => friendStatus(l, f),
    };
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            FriendFace(friend: f, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(f.nickname, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(status, style: t.textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l.poke,
            onPressed: () => pokeFriend(context, ref, f),
            icon: const Text('👉', style: TextStyle(fontSize: 20)),
          ),
          IconButton(
            tooltip: l.sendCoffee,
            onPressed: () => coffeeFriend(context, ref, f),
            icon: const Text('☕', style: TextStyle(fontSize: 20)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: chat.isEmpty
                ? Center(child: Text(l.chatEmpty(f.nickname), style: t.textTheme.titleMedium))
                : ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    itemCount: chat.length,
                    itemBuilder: (_, i) => _Bubble(message: chat[i]),
                  ),
          ),
          // No free text: friends talk in ready-made, friendly lines only,
          // so there is nothing to moderate.
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  for (final (i, q) in [l.quick1, l.quick2, l.quick3, l.quick4].indexed)
                    if (i != 1)
                    ActionChip(label: Text(q), onPressed: () => _quick(i + 1)),
                  for (final e in quickEmoji)
                    ActionChip(label: Text(e), onPressed: () => _emoji(e)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final mine = message.mine;
    final time = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(message.at));
    return Align(
      alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 7),
          decoration: BoxDecoration(
            color: mine ? cs.primary : cs.surfaceContainerHighest,
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(18),
              topEnd: const Radius.circular(18),
              bottomStart: Radius.circular(mine ? 18 : 4),
              bottomEnd: Radius.circular(mine ? 4 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                messageText(context.l10n, message),
                style: TextStyle(color: mine ? cs.onPrimary : cs.onSurface, fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text(
                time,
                style: TextStyle(
                  fontSize: 11,
                  color: (mine ? cs.onPrimary : cs.onSurface).withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

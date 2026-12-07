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
    switch (m.reply) {
      1 => l.reply1,
      2 => l.reply2,
      3 => l.reply3,
      _ => l.reply4,
    };

/// A chat with one friend: bubbles, quick lines and a text field.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key, required this.friendId});
  final String friendId;

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _text = TextEditingController();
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
    _text.dispose();
    super.dispose();
  }

  void _send(String text) {
    if (_social.sendMessage(widget.friendId, text)) {
      HapticFeedback.selectionClick();
      _text.clear();
    }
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
      Presence.inRoom => l.friendInRoom(f.roomTitle ?? ''),
      Presence.online => l.friendOnline,
      Presence.offline => l.friendOffline,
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
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final q in [l.quick1, l.quick2, l.quick3, l.quick4])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ActionChip(label: Text(q), onPressed: () => _send(q)),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: SocialRules.maxMessage,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: l.chatHint,
                        counterText: '',
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    tooltip: l.chatSend,
                    onPressed: () => _send(_text.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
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

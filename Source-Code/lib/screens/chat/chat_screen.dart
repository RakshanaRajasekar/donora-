import 'package:material_ui/material_ui.dart';

import '../../core/formatters.dart';
import '../../models/chat_message.dart';
import '../../models/donation_connection.dart';
import '../../providers/donora_store.dart';
import '../../widgets/report_user_sheet.dart';
import '../../widgets/status_badge.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.store,
    required this.connection,
    this.currentUserName,
  });

  final DonoraStore store;
  final DonationConnection connection;
  final String? currentUserName;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const List<String> _quickReplies = [
    'On my way for pickup',
    'Sharing exact landmark',
    'Still available?',
    'Thank you so much!',
  ];

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _messageController.clear();
    await widget.store.sendChatMessage(
      connectionId: widget.connection.id,
      senderName: widget.currentUserName ?? 'You',
      text: trimmed,
      isFromCurrentUser: true,
    );
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final conn = widget.connection;

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final messages = widget.store.messagesForConnection(conn.id);

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conn.donorName == widget.currentUserName
                      ? conn.receiverName
                      : conn.donorName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  conn.itemTitle,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Report user',
                onPressed: () => ReportUserSheet.show(
                  context,
                  store: widget.store,
                  targetName: conn.donorName == widget.currentUserName
                      ? conn.receiverName
                      : conn.donorName,
                  reporterName: widget.currentUserName ?? 'Community Member',
                ),
                icon: const Icon(Icons.flag_outlined),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: StatusBadge(
                  label: conn.status.label,
                  color: conn.status.color,
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: messages.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'No messages yet. Say hello to coordinate pickup or delivery!',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          return _MessageBubble(message: messages[index]);
                        },
                      ),
              ),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    for (final reply in _quickReplies)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(
                            reply,
                            style: const TextStyle(fontSize: 12),
                          ),
                          onPressed: () => _send(reply),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('chat_message_input'),
                          controller: _messageController,
                          textInputAction: TextInputAction.send,
                          onSubmitted: _send,
                          decoration: const InputDecoration(
                            hintText: 'Write a message...',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        key: const ValueKey('chat_send_button'),
                        tooltip: 'Send message',
                        onPressed: () => _send(_messageController.text),
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isMe = message.isFromCurrentUser;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isMe
              ? colors.primary
              : theme.cardTheme.color ?? colors.surfaceContainerHighest,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isMe ? 18 : 4),
            bottomRight: Radius.circular(isMe ? 4 : 18),
          ),
          border: isMe
              ? null
              : Border.all(
                  color: colors.outlineVariant.withValues(alpha: 0.45),
                ),
        ),
        child: Column(
          crossAxisAlignment:
              isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (!isMe) ...[
              Text(
                message.senderName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(
              message.text,
              style: TextStyle(
                color: isMe ? Colors.white : colors.onSurface,
                fontSize: 14,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DonoraFormatters.relativeDate(message.sentAt),
              style: TextStyle(
                color: isMe
                    ? Colors.white.withValues(alpha: 0.72)
                    : colors.onSurfaceVariant,
                fontSize: 10.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

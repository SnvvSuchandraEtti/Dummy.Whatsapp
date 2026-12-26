import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/chat_models.dart';
import '../state/relay_controller.dart';
import '../widgets/avatar_badge.dart';

class ChatsView extends StatelessWidget {
  const ChatsView({
    super.key,
    required this.controller,
    required this.isSplitPane,
    required this.onOpenNewGroup,
  });

  final RelayController controller;
  final bool isSplitPane;
  final VoidCallback onOpenNewGroup;

  @override
  Widget build(BuildContext context) {
    final active = controller.activeConversation;

    if (isSplitPane) {
      return Row(
        children: [
          SizedBox(
            width: 348,
            child: _ConversationListPane(
              controller: controller,
              onOpenNewGroup: onOpenNewGroup,
              onTapConversation: (c) => controller.selectConversation(c.id),
            ),
          ),
          VerticalDivider(
            width: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          Expanded(
            child: active == null
                ? _EmptyThreadPlaceholder(onOpenNewGroup: onOpenNewGroup)
                : _ChatThreadPane(
                    conversation: active,
                    controller: controller,
                    showBackButton: false,
                  ),
          ),
        ],
      );
    }

    if (active != null) {
      return _ChatThreadPane(
        conversation: active,
        controller: controller,
        showBackButton: true,
        onBack: () => controller.selectConversation(null),
      );
    }

    return _ConversationListPane(
      controller: controller,
      onOpenNewGroup: onOpenNewGroup,
      onTapConversation: (c) => controller.selectConversation(c.id),
    );
  }
}

class _ConversationListPane extends StatefulWidget {
  const _ConversationListPane({
    required this.controller,
    required this.onOpenNewGroup,
    required this.onTapConversation,
  });

  final RelayController controller;
  final VoidCallback onOpenNewGroup;
  final ValueChanged<Conversation> onTapConversation;

  @override
  State<_ConversationListPane> createState() => _ConversationListPaneState();
}

class _ConversationListPaneState extends State<_ConversationListPane> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = widget.controller.filteredConversations;

    if (_searchCtrl.text != widget.controller.searchQuery) {
      _searchCtrl.value = TextEditingValue(
        text: widget.controller.searchQuery,
        selection: TextSelection.collapsed(
          offset: widget.controller.searchQuery.length,
        ),
      );
    }

    return ColoredBox(
      color: colors.surface,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
            child: Row(
              children: [
                Text(
                  'Chats',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                IconButton.filledTonal(
                  tooltip: 'New demo group',
                  onPressed: widget.onOpenNewGroup,
                  icon: const Icon(Icons.group_add_outlined, size: 20),
                ),
              ],
            ),
          ),

          // Live inline search (replaces crashing SearchDelegate)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: TextField(
              controller: _searchCtrl,
              onChanged: widget.controller.setSearchQuery,
              decoration: InputDecoration(
                isDense: true,
                hintText: 'Search contacts or messages',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: widget.controller.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchCtrl.clear();
                          widget.controller.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                filled: true,
                fillColor: colors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Filter chips
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: widget.controller.filter == ChatFilter.all,
                    onSelected: (_) => widget.controller.setFilter(ChatFilter.all),
                  ),
                  ChoiceChip(
                    label: const Text('Unread'),
                    selected: widget.controller.filter == ChatFilter.unread,
                    onSelected: (_) =>
                        widget.controller.setFilter(ChatFilter.unread),
                  ),
                  ChoiceChip(
                    label: const Text('Pinned'),
                    selected: widget.controller.filter == ChatFilter.pinned,
                    onSelected: (_) =>
                        widget.controller.setFilter(ChatFilter.pinned),
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: colors.outlineVariant),

          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 36,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No matching chats',
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try a different search term or reset your filter.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              widget.controller.setSearchQuery('');
                              widget.controller.setFilter(ChatFilter.all);
                            },
                            child: const Text('Clear filters'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => Divider(
                      height: 1,
                      indent: 72,
                      color: colors.outlineVariant.withValues(alpha: 0.65),
                    ),
                    itemBuilder: (context, index) {
                      final chat = items[index];
                      final last = chat.lastMessage;
                      final bool selected =
                          widget.controller.activeChatId == chat.id;
                      return Material(
                        color: selected
                            ? colors.primary.withValues(alpha: 0.10)
                            : Colors.transparent,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 4,
                          ),
                          leading: AvatarBadge(
                            initials: chat.initials,
                            color: chat.avatarColor,
                            showOnlineDot: chat.isOnline,
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  chat.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    fontWeight: chat.unreadCount > 0
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (last != null) ...[
                                const SizedBox(width: 6),
                                Text(
                                  formatShortTime(last.timestamp),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: chat.unreadCount > 0
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                    fontWeight: chat.unreadCount > 0
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Row(
                              children: [
                                if (last != null && last.isMe) ...[
                                  Icon(
                                    Icons.done_all_rounded,
                                    size: 15,
                                    color: last.status == DeliveryStatus.read
                                        ? colors.primary
                                        : colors.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                Expanded(
                                  child: Text(
                                    last?.text ?? 'No messages yet',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                if (chat.isMuted) ...[
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.volume_off_outlined,
                                    size: 14,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ],
                                if (chat.isPinned) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.push_pin_rounded,
                                    size: 14,
                                    color: colors.primary,
                                  ),
                                ],
                                if (chat.unreadCount > 0) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0E7490),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${chat.unreadCount}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          onTap: () => widget.onTapConversation(chat),
                        ),
                      );
                    },
                  ),
          ),

          // Practice disclaimer footer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: Text(
              'Practice UI clone · Not affiliated with WhatsApp · Demo data only',
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontSize: 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyThreadPlaceholder extends StatelessWidget {
  const _EmptyThreadPlaceholder({required this.onOpenNewGroup});

  final VoidCallback onOpenNewGroup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ColoredBox(
      color: colors.surfaceContainerLow,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.forum_outlined,
                    size: 30,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Select a conversation',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pick a demo chat from the list to read messages, star items, pin threads, or send a local test message. Nothing leaves your browser.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: onOpenNewGroup,
                  icon: const Icon(Icons.group_add_outlined, size: 18),
                  label: const Text('Create demo group'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatThreadPane extends StatefulWidget {
  const _ChatThreadPane({
    required this.conversation,
    required this.controller,
    required this.showBackButton,
    this.onBack,
  });

  final Conversation conversation;
  final RelayController controller;
  final bool showBackButton;
  final VoidCallback? onBack;

  @override
  State<_ChatThreadPane> createState() => _ChatThreadPaneState();
}

class _ChatThreadPaneState extends State<_ChatThreadPane> {
  final TextEditingController _composer = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _composer.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _composer.text.trim();
    if (text.isEmpty) return;
    widget.controller.sendMessage(widget.conversation.id, text);
    _composer.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear demo thread?'),
        content: Text(
          'This removes all messages inside "${widget.conversation.title}" locally.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear messages'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.controller.clearThread(widget.conversation.id);
    }
  }

  void _showDemoCallDialog(bool isVideo) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isVideo ? 'Demo Video Call' : 'Demo Voice Call'),
        content: Text(
          'Simulated ${isVideo ? 'video' : 'voice'} call with ${widget.conversation.title}. '
          'No microphone, camera, or network connection is used.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('End demo call'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final chat = widget.conversation;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      children: [
        // Thread header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(bottom: BorderSide(color: colors.outlineVariant)),
          ),
          child: Row(
            children: [
              if (widget.showBackButton)
                IconButton(
                  tooltip: 'Back to chats',
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              AvatarBadge(
                initials: chat.initials,
                color: chat.avatarColor,
                radius: 20,
                showOnlineDot: chat.isOnline,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chat.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      chat.isOnline ? 'Online · ${chat.roleLabel}' : chat.roleLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: chat.isOnline
                            ? const Color(0xFF16A34A)
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Start demo voice call',
                onPressed: () => _showDemoCallDialog(false),
                icon: const Icon(Icons.call_outlined),
              ),
              IconButton(
                tooltip: 'Start demo video call',
                onPressed: () => _showDemoCallDialog(true),
                icon: const Icon(Icons.videocam_outlined),
              ),
              PopupMenuButton<String>(
                tooltip: 'Conversation options',
                onSelected: (value) {
                  if (value == 'pin') widget.controller.togglePin(chat.id);
                  if (value == 'mute') widget.controller.toggleMute(chat.id);
                  if (value == 'clear') _confirmClear();
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'pin',
                    child: Text(chat.isPinned ? 'Unpin chat' : 'Pin chat'),
                  ),
                  PopupMenuItem(
                    value: 'mute',
                    child: Text(chat.isMuted ? 'Unmute chat' : 'Mute chat'),
                  ),
                  const PopupMenuItem(
                    value: 'clear',
                    child: Text('Clear messages'),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Messages area
        Expanded(
          child: ColoredBox(
            color: colors.surfaceContainerLow,
            child: chat.messages.isEmpty
                ? Center(
                    child: Text(
                      'No messages in this thread yet. Send one below.',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount: chat.messages.length,
                    itemBuilder: (context, index) {
                      final msg = chat.messages[index];
                      final bubbleColor = msg.isMe
                          ? const Color(0xFF0E7490)
                          : (isDark ? const Color(0xFF1E293B) : Colors.white);
                      final fgColor = msg.isMe ? Colors.white : colors.onSurface;
                      final metaColor = msg.isMe
                          ? Colors.white.withValues(alpha: 0.82)
                          : colors.onSurfaceVariant;

                      return Align(
                        alignment: msg.isMe
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 460),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.fromLTRB(14, 10, 10, 8),
                            decoration: BoxDecoration(
                              color: bubbleColor,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(14),
                                topRight: const Radius.circular(14),
                                bottomLeft: Radius.circular(msg.isMe ? 14 : 4),
                                bottomRight: Radius.circular(msg.isMe ? 4 : 14),
                              ),
                              border: msg.isMe
                                  ? null
                                  : Border.all(color: colors.outlineVariant),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (chat.isGroup && !msg.isMe) ...[
                                  Text(
                                    msg.senderName,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                ],
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        msg.text,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(color: fgColor),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(99),
                                      onTap: () => widget.controller
                                          .toggleStarMessage(chat.id, msg.id),
                                      child: Padding(
                                        padding: const EdgeInsets.all(2),
                                        child: Icon(
                                          msg.isStarred
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 16,
                                          color: msg.isStarred
                                              ? const Color(0xFFF59E0B)
                                              : metaColor,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      formatShortTime(msg.timestamp),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: metaColor,
                                      ),
                                    ),
                                    if (msg.isMe) ...[
                                      const SizedBox(width: 4),
                                      Icon(
                                        Icons.done_all_rounded,
                                        size: 14,
                                        color: metaColor,
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),

        // Message composer
        Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _composer,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _send(),
                  decoration: InputDecoration(
                    hintText: 'Write a demo message (Enter to send)',
                    isDense: true,
                    filled: true,
                    fillColor: colors.surfaceContainerLow,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF0E7490),
                  foregroundColor: Colors.white,
                ),
                tooltip: 'Send message',
                onPressed: _send,
                icon: const Icon(Icons.send_rounded, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

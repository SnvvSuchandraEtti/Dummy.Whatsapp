import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/demo_data.dart';
import '../models/chat_models.dart';

enum ChatFilter { all, unread, pinned }

class StarredEntry {
  const StarredEntry({
    required this.conversationId,
    required this.conversationTitle,
    required this.message,
  });

  final String conversationId;
  final String conversationTitle;
  final ChatMessage message;
}

class RelayController extends ChangeNotifier {
  static const String _storageKey = 'relay_demo_state_v1';

  List<Conversation> _conversations = buildDemoConversations();
  List<StatusUpdate> _statuses = buildDemoStatuses();
  final List<CallEntry> _calls = buildDemoCalls();
  final List<SharedMediaItem> _media = buildDemoMedia();

  String? _activeChatId;
  String _searchQuery = '';
  ChatFilter _filter = ChatFilter.all;
  bool _missedCallsOnly = false;
  bool _demoAutoReply = true;
  ThemeMode _themeMode = ThemeMode.light;
  int _replyCursor = 0;
  bool _disposed = false;
  final List<Timer> _pendingTimers = [];

  List<Conversation> get allConversations => List.unmodifiable(_conversations);
  List<StatusUpdate> get statuses => List.unmodifiable(_statuses);
  List<CallEntry> get calls => _missedCallsOnly
      ? _calls.where((c) => c.kind == CallKind.missed).toList()
      : List.unmodifiable(_calls);
  List<SharedMediaItem> get media => List.unmodifiable(_media);

  String? get activeChatId => _activeChatId;
  String get searchQuery => _searchQuery;
  ChatFilter get filter => _filter;
  bool get missedCallsOnly => _missedCallsOnly;
  bool get demoAutoReply => _demoAutoReply;
  ThemeMode get themeMode => _themeMode;

  Conversation? get activeConversation {
    if (_activeChatId == null) return null;
    for (final c in _conversations) {
      if (c.id == _activeChatId) return c;
    }
    return null;
  }

  int get totalUnreadCount =>
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  List<Conversation> get filteredConversations {
    final q = _searchQuery.trim().toLowerCase();
    final items = _conversations.where((c) {
      if (_filter == ChatFilter.unread && c.unreadCount == 0) return false;
      if (_filter == ChatFilter.pinned && !c.isPinned) return false;
      if (q.isEmpty) return true;
      final inTitle = c.title.toLowerCase().contains(q);
      final inRole = c.roleLabel.toLowerCase().contains(q);
      final inMsg = c.messages.any((m) => m.text.toLowerCase().contains(q));
      return inTitle || inRole || inMsg;
    }).toList();

    items.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      final aTime = a.lastMessage?.timestamp ?? DateTime(2000);
      final bTime = b.lastMessage?.timestamp ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });
    return items;
  }

  List<StarredEntry> get starredEntries {
    final out = <StarredEntry>[];
    for (final c in _conversations) {
      for (final m in c.messages) {
        if (m.isStarred) {
          out.add(StarredEntry(
            conversationId: c.id,
            conversationTitle: c.title,
            message: m,
          ));
        }
      }
    }
    out.sort((a, b) => b.message.timestamp.compareTo(a.message.timestamp));
    return out;
  }

  Future<void> loadState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return;
      final rawChats = decoded['conversations'];
      if (rawChats is List && rawChats.isNotEmpty) {
        _conversations = rawChats
            .whereType<Map<String, dynamic>>()
            .map(Conversation.fromJson)
            .toList();
      }
      _demoAutoReply = decoded['demoAutoReply'] as bool? ?? true;
      final dark = decoded['isDark'] as bool? ?? false;
      _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
      _notify();
    } catch (_) {
      // Keep default in-memory demo data if storage is unavailable.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = jsonEncode({
        'conversations': _conversations.map((c) => c.toJson()).toList(),
        'demoAutoReply': _demoAutoReply,
        'isDark': _themeMode == ThemeMode.dark,
      });
      await prefs.setString(_storageKey, payload);
    } catch (_) {
      // Ignore persistence failures so demo remains interactive.
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _notify();
  }

  void setFilter(ChatFilter filter) {
    _filter = filter;
    _notify();
  }

  void selectConversation(String? id) {
    _activeChatId = id;
    if (id != null) {
      _conversations = _conversations
          .map((c) => c.id == id ? c.copyWith(unreadCount: 0) : c)
          .toList();
      _persist();
    }
    _notify();
  }

  void sendMessage(String conversationId, String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final newMsg = ChatMessage(
      id: 'm-${DateTime.now().microsecondsSinceEpoch}',
      senderName: 'You',
      text: text,
      timestampIso: DateTime.now().toIso8601String(),
      isMe: true,
      status: DeliveryStatus.delivered,
    );

    _conversations = _conversations.map((c) {
      if (c.id != conversationId) return c;
      return c.copyWith(
        messages: [...c.messages, newMsg],
        unreadCount: 0,
      );
    }).toList();
    _notify();
    _persist();

    if (_demoAutoReply) {
      final timer = Timer(const Duration(milliseconds: 900), () {
        if (_disposed) return;
        final exists = _conversations.any((c) => c.id == conversationId);
        if (!exists) return;
        final replyText = kDemoReplies[_replyCursor % kDemoReplies.length];
        _replyCursor++;
        final target =
            _conversations.firstWhere((c) => c.id == conversationId);
        final reply = ChatMessage(
          id: 'r-${DateTime.now().microsecondsSinceEpoch}',
          senderName: target.isGroup ? 'Demo Member' : target.title,
          text: replyText,
          timestampIso: DateTime.now().toIso8601String(),
          isMe: false,
        );
        _conversations = _conversations.map((c) {
          if (c.id != conversationId) return c;
          final updatedMsgs = c.messages
              .map((m) =>
                  m.id == newMsg.id ? m.copyWith(status: DeliveryStatus.read) : m)
              .toList();
          return c.copyWith(
            messages: [...updatedMsgs, reply],
            unreadCount: _activeChatId == conversationId ? 0 : c.unreadCount + 1,
          );
        }).toList();
        _notify();
        _persist();
      });
      _pendingTimers.add(timer);
    }
  }

  void togglePin(String conversationId) {
    _conversations = _conversations
        .map((c) => c.id == conversationId ? c.copyWith(isPinned: !c.isPinned) : c)
        .toList();
    _notify();
    _persist();
  }

  void toggleMute(String conversationId) {
    _conversations = _conversations
        .map((c) => c.id == conversationId ? c.copyWith(isMuted: !c.isMuted) : c)
        .toList();
    _notify();
    _persist();
  }

  void toggleStarMessage(String conversationId, String messageId) {
    _conversations = _conversations.map((c) {
      if (c.id != conversationId) return c;
      return c.copyWith(
        messages: c.messages
            .map((m) =>
                m.id == messageId ? m.copyWith(isStarred: !m.isStarred) : m)
            .toList(),
      );
    }).toList();
    _notify();
    _persist();
  }

  void clearThread(String conversationId) {
    _conversations = _conversations
        .map((c) => c.id == conversationId ? c.copyWith(messages: []) : c)
        .toList();
    _notify();
    _persist();
  }

  String? createGroup(String name, String membersNote) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Enter a group or chat name.';
    if (_conversations
        .any((c) => c.title.toLowerCase() == trimmed.toLowerCase())) {
      return 'A conversation named "$trimmed" already exists.';
    }
    final words = trimmed.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final initials = words.length >= 2
        ? '${words[0][0]}${words[1][0]}'.toUpperCase()
        : trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
    final color = kGroupColorOptions[_conversations.length % kGroupColorOptions.length];
    final id = 'g-${DateTime.now().microsecondsSinceEpoch}';

    final group = Conversation(
      id: id,
      title: trimmed,
      roleLabel: membersNote.trim().isEmpty
          ? 'Demo group · Created locally'
          : '${membersNote.trim()} · Demo group',
      initials: initials,
      avatarColorValue: color,
      isGroup: true,
      messages: [
        ChatMessage(
          id: 'sys-$id',
          senderName: 'Relay',
          text: 'Group created locally for demo use. Send a message to test the thread.',
          timestampIso: DateTime.now().toIso8601String(),
          isMe: false,
        ),
      ],
    );
    _conversations = [group, ..._conversations];
    _activeChatId = id;
    _notify();
    _persist();
    return null;
  }

  void markStatusSeen(String statusId) {
    _statuses = _statuses
        .map((s) => s.id == statusId ? s.copyWith(seen: true) : s)
        .toList();
    _notify();
  }

  void setMissedCallsOnly(bool value) {
    _missedCallsOnly = value;
    _notify();
  }

  void setDemoAutoReply(bool value) {
    _demoAutoReply = value;
    _notify();
    _persist();
  }

  void toggleThemeMode() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _notify();
    _persist();
  }

  Future<void> resetDemoData() async {
    for (final t in _pendingTimers) {
      t.cancel();
    }
    _pendingTimers.clear();
    _conversations = buildDemoConversations();
    _statuses = buildDemoStatuses();
    _activeChatId = null;
    _searchQuery = '';
    _filter = ChatFilter.all;
    _notify();
    await _persist();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final t in _pendingTimers) {
      t.cancel();
    }
    super.dispose();
  }
}

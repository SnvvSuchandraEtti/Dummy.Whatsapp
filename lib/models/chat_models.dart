import 'package:flutter/material.dart';

enum DeliveryStatus { sent, delivered, read }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.senderName,
    required this.text,
    required this.timestampIso,
    required this.isMe,
    this.status = DeliveryStatus.read,
    this.isStarred = false,
  });

  final String id;
  final String senderName;
  final String text;
  final String timestampIso;
  final bool isMe;
  final DeliveryStatus status;
  final bool isStarred;

  DateTime get timestamp => DateTime.tryParse(timestampIso) ?? DateTime.now();

  ChatMessage copyWith({
    bool? isStarred,
    DeliveryStatus? status,
  }) {
    return ChatMessage(
      id: id,
      senderName: senderName,
      text: text,
      timestampIso: timestampIso,
      isMe: isMe,
      status: status ?? this.status,
      isStarred: isStarred ?? this.isStarred,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'senderName': senderName,
        'text': text,
        'timestampIso': timestampIso,
        'isMe': isMe,
        'status': status.name,
        'isStarred': isStarred,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    final statusName = json['status'] as String? ?? 'read';
    final status = DeliveryStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => DeliveryStatus.read,
    );
    return ChatMessage(
      id: json['id'] as String? ?? UniqueKey().toString(),
      senderName: json['senderName'] as String? ?? 'Demo Contact',
      text: json['text'] as String? ?? '',
      timestampIso: json['timestampIso'] as String? ??
          DateTime.now().toIso8601String(),
      isMe: json['isMe'] as bool? ?? false,
      status: status,
      isStarred: json['isStarred'] as bool? ?? false,
    );
  }
}

class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.roleLabel,
    required this.initials,
    required this.avatarColorValue,
    required this.messages,
    this.isGroup = false,
    this.isPinned = false,
    this.isMuted = false,
    this.isOnline = false,
    this.unreadCount = 0,
  });

  final String id;
  final String title;
  final String roleLabel;
  final String initials;
  final int avatarColorValue;
  final List<ChatMessage> messages;
  final bool isGroup;
  final bool isPinned;
  final bool isMuted;
  final bool isOnline;
  final int unreadCount;

  Color get avatarColor => Color(avatarColorValue);
  ChatMessage? get lastMessage => messages.isEmpty ? null : messages.last;

  Conversation copyWith({
    String? title,
    List<ChatMessage>? messages,
    bool? isPinned,
    bool? isMuted,
    int? unreadCount,
  }) {
    return Conversation(
      id: id,
      title: title ?? this.title,
      roleLabel: roleLabel,
      initials: initials,
      avatarColorValue: avatarColorValue,
      messages: messages ?? this.messages,
      isGroup: isGroup,
      isPinned: isPinned ?? this.isPinned,
      isMuted: isMuted ?? this.isMuted,
      isOnline: isOnline,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'roleLabel': roleLabel,
        'initials': initials,
        'avatarColorValue': avatarColorValue,
        'messages': messages.map((m) => m.toJson()).toList(),
        'isGroup': isGroup,
        'isPinned': isPinned,
        'isMuted': isMuted,
        'isOnline': isOnline,
        'unreadCount': unreadCount,
      };

  factory Conversation.fromJson(Map<String, dynamic> json) {
    final rawMsgs = json['messages'];
    final msgs = rawMsgs is List
        ? rawMsgs
            .whereType<Map<String, dynamic>>()
            .map(ChatMessage.fromJson)
            .toList()
        : <ChatMessage>[];
    return Conversation(
      id: json['id'] as String? ?? UniqueKey().toString(),
      title: json['title'] as String? ?? 'Conversation',
      roleLabel: json['roleLabel'] as String? ?? 'Demo contact',
      initials: json['initials'] as String? ?? 'DC',
      avatarColorValue: (json['avatarColorValue'] as num?)?.toInt() ?? 0xFF0E7490,
      messages: msgs,
      isGroup: json['isGroup'] as bool? ?? false,
      isPinned: json['isPinned'] as bool? ?? false,
      isMuted: json['isMuted'] as bool? ?? false,
      isOnline: json['isOnline'] as bool? ?? false,
      unreadCount: (json['unreadCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class StatusUpdate {
  const StatusUpdate({
    required this.id,
    required this.author,
    required this.initials,
    required this.colorValue,
    required this.timeLabel,
    required this.caption,
    required this.bgHex,
    this.seen = false,
  });

  final String id;
  final String author;
  final String initials;
  final int colorValue;
  final String timeLabel;
  final String caption;
  final int bgHex;
  final bool seen;

  StatusUpdate copyWith({bool? seen}) => StatusUpdate(
        id: id,
        author: author,
        initials: initials,
        colorValue: colorValue,
        timeLabel: timeLabel,
        caption: caption,
        bgHex: bgHex,
        seen: seen ?? this.seen,
      );
}

enum CallKind { incoming, outgoing, missed }

class CallEntry {
  const CallEntry({
    required this.id,
    required this.contactName,
    required this.initials,
    required this.colorValue,
    required this.kind,
    required this.isVideo,
    required this.timeLabel,
    required this.durationLabel,
  });

  final String id;
  final String contactName;
  final String initials;
  final int colorValue;
  final CallKind kind;
  final bool isVideo;
  final String timeLabel;
  final String durationLabel;
}

class SharedMediaItem {
  const SharedMediaItem({
    required this.id,
    required this.title,
    required this.fromChat,
    required this.typeLabel,
    required this.dateLabel,
    required this.accentHex,
    required this.iconCode,
  });

  final String id;
  final String title;
  final String fromChat;
  final String typeLabel;
  final String dateLabel;
  final int accentHex;
  final IconData iconCode;
}

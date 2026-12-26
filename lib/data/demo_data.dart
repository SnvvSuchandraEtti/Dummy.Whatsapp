import 'package:flutter/material.dart';

import '../models/chat_models.dart';

String _isoMinutesAgo(int minutes) {
  return DateTime.now()
      .subtract(Duration(minutes: minutes))
      .toIso8601String();
}

String formatShortTime(DateTime dt) {
  final int h = dt.hour;
  final int m = dt.minute;
  final String period = h >= 12 ? 'PM' : 'AM';
  final int hour12 = h % 12 == 0 ? 12 : h % 12;
  final String minStr = m.toString().padLeft(2, '0');
  return '$hour12:$minStr $period';
}

List<Conversation> buildDemoConversations() {
  return [
    Conversation(
      id: 'c-ananya',
      title: 'Ananya Rao',
      roleLabel: 'Product Designer · Demo',
      initials: 'AR',
      avatarColorValue: 0xFF0E7490,
      isPinned: true,
      isOnline: true,
      messages: [
        ChatMessage(
          id: 'm-1',
          senderName: 'Ananya Rao',
          text: 'Morning! Did the spacing scale on the chat bubbles feel better after shrinking the header?',
          timestampIso: _isoMinutesAgo(48),
          isMe: false,
        ),
        ChatMessage(
          id: 'm-2',
          senderName: 'You',
          text: 'Way cleaner. The desktop split pane breathes nicely at 1440px now.',
          timestampIso: _isoMinutesAgo(42),
          isMe: true,
          status: DeliveryStatus.read,
        ),
        ChatMessage(
          id: 'm-3',
          senderName: 'Ananya Rao',
          text: 'Awesome — send over the final dark-mode check when you have a minute.',
          timestampIso: _isoMinutesAgo(18),
          isMe: false,
          isStarred: true,
        ),
      ],
    ),
    Conversation(
      id: 'c-study',
      title: 'Web Dev Study Group',
      roleLabel: '4 members · Demo group',
      initials: 'WD',
      avatarColorValue: 0xFF334155,
      isGroup: true,
      isPinned: true,
      unreadCount: 2,
      messages: [
        ChatMessage(
          id: 'm-4',
          senderName: 'Rohan',
          text: 'Reminder: we are walking through responsive CSS Grid patterns at 6 PM.',
          timestampIso: _isoMinutesAgo(190),
          isMe: false,
        ),
        ChatMessage(
          id: 'm-5',
          senderName: 'Meera',
          text: 'I posted the starter layout notes in the shared folder.',
          timestampIso: _isoMinutesAgo(125),
          isMe: false,
          isStarred: true,
        ),
        ChatMessage(
          id: 'm-6',
          senderName: 'Kabir',
          text: 'Perfect, I will bring the keyboard-navigation checklist too.',
          timestampIso: _isoMinutesAgo(64),
          isMe: false,
        ),
      ],
    ),
    Conversation(
      id: 'c-rohan',
      title: 'Rohan Kulkarni',
      roleLabel: 'Frontend Engineer · Demo',
      initials: 'RK',
      avatarColorValue: 0xFF0F766E,
      isOnline: true,
      unreadCount: 1,
      messages: [
        ChatMessage(
          id: 'm-7',
          senderName: 'Rohan Kulkarni',
          text: 'Caught that SearchDelegate bug — calling setState inside build was triggering the red overlay.',
          timestampIso: _isoMinutesAgo(95),
          isMe: false,
        ),
        ChatMessage(
          id: 'm-8',
          senderName: 'You',
          text: 'Good catch! Switched to an inline search bar with filter chips.',
          timestampIso: _isoMinutesAgo(91),
          isMe: true,
          status: DeliveryStatus.read,
        ),
        ChatMessage(
          id: 'm-9',
          senderName: 'Rohan Kulkarni',
          text: 'Much smoother. Let me know if you want to pair on widget tests.',
          timestampIso: _isoMinutesAgo(83),
          isMe: false,
        ),
      ],
    ),
    Conversation(
      id: 'c-meera',
      title: 'Meera Nair',
      roleLabel: 'QA Lead · Demo',
      initials: 'MN',
      avatarColorValue: 0xFF4338CA,
      messages: [
        ChatMessage(
          id: 'm-10',
          senderName: 'Meera Nair',
          text: 'Verified mobile width at 375px — bottom nav switches cleanly and nothing overflows.',
          timestampIso: _isoMinutesAgo(310),
          isMe: false,
        ),
        ChatMessage(
          id: 'm-11',
          senderName: 'You',
          text: 'Thanks Meera! Appreciate the fast pass.',
          timestampIso: _isoMinutesAgo(298),
          isMe: true,
          status: DeliveryStatus.delivered,
        ),
      ],
    ),
    Conversation(
      id: 'c-vikram',
      title: 'Vikram Desai',
      roleLabel: 'Backend Developer · Demo',
      initials: 'VD',
      avatarColorValue: 0xFFB45309,
      isMuted: true,
      messages: [
        ChatMessage(
          id: 'm-12',
          senderName: 'Vikram Desai',
          text: 'Local demo mode keeps everything in browser storage — zero external servers needed.',
          timestampIso: _isoMinutesAgo(540),
          isMe: false,
        ),
      ],
    ),
    Conversation(
      id: 'c-trek',
      title: 'Weekend Trek Crew',
      roleLabel: '6 members · Demo group',
      initials: 'WT',
      avatarColorValue: 0xFF15803D,
      isGroup: true,
      isMuted: true,
      messages: [
        ChatMessage(
          id: 'm-13',
          senderName: 'Priya',
          text: 'Saturday trailhead meetup is 6:30 AM sharp. Bring water and light jackets!',
          timestampIso: _isoMinutesAgo(760),
          isMe: false,
        ),
        ChatMessage(
          id: 'm-14',
          senderName: 'You',
          text: 'Count me in — packing an extra thermos.',
          timestampIso: _isoMinutesAgo(720),
          isMe: true,
          status: DeliveryStatus.read,
        ),
      ],
    ),
    Conversation(
      id: 'c-priya',
      title: 'Priya Menon',
      roleLabel: 'Writer · Demo',
      initials: 'PM',
      avatarColorValue: 0xFF9D174D,
      messages: [
        ChatMessage(
          id: 'm-15',
          senderName: 'Priya Menon',
          text: 'Sent a quick edit on the README copy so it reads naturally without filler.',
          timestampIso: _isoMinutesAgo(1440),
          isMe: false,
        ),
      ],
    ),
  ];
}

List<StatusUpdate> buildDemoStatuses() {
  return const [
    StatusUpdate(
      id: 's-1',
      author: 'Ananya Rao',
      initials: 'AR',
      colorValue: 0xFF0E7490,
      timeLabel: '22 min ago',
      caption: 'Refining contrast tokens for Slate light & dark palettes.',
      bgHex: 0xFF0E7490,
    ),
    StatusUpdate(
      id: 's-2',
      author: 'Rohan Kulkarni',
      initials: 'RK',
      colorValue: 0xFF0F766E,
      timeLabel: '1 hr ago',
      caption: 'Zero build-phase setState warnings left in the search view.',
      bgHex: 0xFF0F766E,
    ),
    StatusUpdate(
      id: 's-3',
      author: 'Meera Nair',
      initials: 'MN',
      colorValue: 0xFF4338CA,
      timeLabel: '3 hrs ago',
      caption: 'Testing responsive breakpoints: 375px, 768px, and 1440px.',
      bgHex: 0xFF3730A3,
      seen: true,
    ),
    StatusUpdate(
      id: 's-4',
      author: 'Priya Menon',
      initials: 'PM',
      colorValue: 0xFF9D174D,
      timeLabel: 'Yesterday',
      caption: 'Evening coffee + editing technical documentation.',
      bgHex: 0xFF831843,
      seen: true,
    ),
  ];
}

List<CallEntry> buildDemoCalls() {
  return const [
    CallEntry(
      id: 'call-1',
      contactName: 'Ananya Rao',
      initials: 'AR',
      colorValue: 0xFF0E7490,
      kind: CallKind.incoming,
      isVideo: true,
      timeLabel: 'Today, 10:15 AM',
      durationLabel: '12 min',
    ),
    CallEntry(
      id: 'call-2',
      contactName: 'Rohan Kulkarni',
      initials: 'RK',
      colorValue: 0xFF0F766E,
      kind: CallKind.missed,
      isVideo: false,
      timeLabel: 'Today, 9:02 AM',
      durationLabel: 'Missed',
    ),
    CallEntry(
      id: 'call-3',
      contactName: 'Web Dev Study Group',
      initials: 'WD',
      colorValue: 0xFF334155,
      kind: CallKind.outgoing,
      isVideo: true,
      timeLabel: 'Yesterday, 6:05 PM',
      durationLabel: '38 min',
    ),
    CallEntry(
      id: 'call-4',
      contactName: 'Meera Nair',
      initials: 'MN',
      colorValue: 0xFF4338CA,
      kind: CallKind.missed,
      isVideo: false,
      timeLabel: 'Yesterday, 2:40 PM',
      durationLabel: 'Missed',
    ),
  ];
}

List<SharedMediaItem> buildDemoMedia() {
  return const [
    SharedMediaItem(
      id: 'sm-1',
      title: 'Layout Grid Spec',
      fromChat: 'Ananya Rao',
      typeLabel: 'Diagram',
      dateLabel: 'Today',
      accentHex: 0xFF0E7490,
      iconCode: Icons.grid_view_rounded,
    ),
    SharedMediaItem(
      id: 'sm-2',
      title: 'CSS Grid Notes',
      fromChat: 'Web Dev Study Group',
      typeLabel: 'Document',
      dateLabel: 'Today',
      accentHex: 0xFF334155,
      iconCode: Icons.description_outlined,
    ),
    SharedMediaItem(
      id: 'sm-3',
      title: 'Search Fix Diff',
      fromChat: 'Rohan Kulkarni',
      typeLabel: 'Snippet',
      dateLabel: 'Yesterday',
      accentHex: 0xFF0F766E,
      iconCode: Icons.code_rounded,
    ),
    SharedMediaItem(
      id: 'sm-4',
      title: 'QA Breakpoints',
      fromChat: 'Meera Nair',
      typeLabel: 'Checklist',
      dateLabel: 'Yesterday',
      accentHex: 0xFF4338CA,
      iconCode: Icons.checklist_rounded,
    ),
    SharedMediaItem(
      id: 'sm-5',
      title: 'Trail Route Map',
      fromChat: 'Weekend Trek Crew',
      typeLabel: 'Map card',
      dateLabel: '2 days ago',
      accentHex: 0xFF15803D,
      iconCode: Icons.map_outlined,
    ),
    SharedMediaItem(
      id: 'sm-6',
      title: 'README Draft',
      fromChat: 'Priya Menon',
      typeLabel: 'Markdown',
      dateLabel: '3 days ago',
      accentHex: 0xFF9D174D,
      iconCode: Icons.article_outlined,
    ),
  ];
}

const List<String> kDemoReplies = [
  'Got it! (Demo auto-reply — no real message was sent.)',
  'Sounds good, thanks for sharing. (Simulated demo reply)',
  'Nice update — keeping this in the local demo thread.',
  'Noted! You can toggle demo auto-replies in Settings.',
];

const List<int> kGroupColorOptions = [
  0xFF0E7490,
  0xFF334155,
  0xFF0F766E,
  0xFF4338CA,
  0xFFB45309,
  0xFF9D174D,
];

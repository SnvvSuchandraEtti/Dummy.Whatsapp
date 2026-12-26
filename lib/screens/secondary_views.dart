import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models/chat_models.dart';
import '../state/relay_controller.dart';
import '../widgets/avatar_badge.dart';

class UpdatesView extends StatelessWidget {
  const UpdatesView({super.key, required this.controller});

  final RelayController controller;

  void _openStatus(BuildContext context, StatusUpdate status) {
    controller.markStatusSeen(status.id);
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Color(status.bgHex),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380, minHeight: 200),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    AvatarBadge(
                      initials: status.initials,
                      color: Colors.white.withValues(alpha: 0.2),
                      radius: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            status.author,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            status.timeLabel,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  status.caption,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Demo status update · Marked as seen',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final unseen = controller.statuses.where((s) => !s.seen).toList();
    final seen = controller.statuses.where((s) => s.seen).toList();

    return _PageFrame(
      eyebrow: 'STATUS UPDATES',
      title: 'Recent Updates',
      subtitle: 'Tap any demo status card to open it and mark it as viewed.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (unseen.isNotEmpty) ...[
            Text(
              'Unread (${unseen.length})',
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: colors.primary, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            for (final s in unseen)
              _StatusTile(status: s, onTap: () => _openStatus(context, s)),
            const SizedBox(height: 20),
          ],
          if (seen.isNotEmpty) ...[
            Text(
              'Viewed (${seen.length})',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            for (final s in seen)
              _StatusTile(status: s, onTap: () => _openStatus(context, s)),
          ],
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({required this.status, required this.onTap});

  final StatusUpdate status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: ListTile(
        leading: AvatarBadge(
          initials: status.initials,
          color: Color(status.colorValue),
          ringColor: status.seen ? colors.outlineVariant : colors.primary,
        ),
        title: Text(
          status.author,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${status.timeLabel} · ${status.caption}'),
        trailing: Icon(
          status.seen ? Icons.check_circle_outline : Icons.circle,
          size: status.seen ? 18 : 10,
          color: status.seen ? colors.onSurfaceVariant : colors.primary,
        ),
        onTap: onTap,
      ),
    );
  }
}

class CallsView extends StatelessWidget {
  const CallsView({super.key, required this.controller});

  final RelayController controller;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final items = controller.calls;

    return _PageFrame(
      eyebrow: 'CALL HISTORY',
      title: 'Demo Calls',
      subtitle: 'Filter missed calls or trigger a simulated call preview.',
      trailing: FilterChip(
        label: const Text('Missed only'),
        selected: controller.missedCallsOnly,
        onSelected: controller.setMissedCallsOnly,
      ),
      child: Column(
        children: items.map((entry) {
          final isMissed = entry.kind == CallKind.missed;
          final arrowIcon = switch (entry.kind) {
            CallKind.incoming => Icons.call_received_rounded,
            CallKind.outgoing => Icons.call_made_rounded,
            CallKind.missed => Icons.call_missed_rounded,
          };
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: colors.outlineVariant),
            ),
            child: ListTile(
              leading: AvatarBadge(
                initials: entry.initials,
                color: Color(entry.colorValue),
              ),
              title: Text(
                entry.contactName,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: isMissed ? const Color(0xFFDC2626) : null,
                ),
              ),
              subtitle: Row(
                children: [
                  Icon(
                    arrowIcon,
                    size: 15,
                    color: isMissed
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF16A34A),
                  ),
                  const SizedBox(width: 5),
                  Text('${entry.timeLabel} · ${entry.durationLabel}'),
                ],
              ),
              trailing: IconButton.outlined(
                tooltip: entry.isVideo ? 'Demo video call' : 'Demo voice call',
                icon: Icon(
                  entry.isVideo
                      ? Icons.videocam_outlined
                      : Icons.call_outlined,
                  size: 19,
                ),
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(
                        entry.isVideo ? 'Demo Video Call' : 'Demo Voice Call',
                      ),
                      content: Text(
                        'Simulated call with ${entry.contactName}. No microphone, camera, or live call is started.',
                      ),
                      actions: [
                        FilledButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class StarredView extends StatelessWidget {
  const StarredView({
    super.key,
    required this.controller,
    required this.onJumpToChat,
  });

  final RelayController controller;
  final ValueChanged<String> onJumpToChat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final entries = controller.starredEntries;

    return _PageFrame(
      eyebrow: 'SAVED MESSAGES',
      title: 'Starred Messages',
      subtitle: 'Tap the star icon on any message inside a chat to collect it here.',
      child: entries.isEmpty
          ? Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.star_outline_rounded,
                    size: 36,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'No starred messages yet',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Open any conversation and tap the star next to a message.',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            )
          : Column(
              children: entries.map((entry) {
                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFF59E0B),
                    ),
                    title: Text(
                      entry.conversationTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${entry.message.text}\n${formatShortTime(entry.message.timestamp)}',
                    ),
                    isThreeLine: true,
                    trailing: TextButton(
                      onPressed: () => onJumpToChat(entry.conversationId),
                      child: const Text('Open'),
                    ),
                  ),
                );
              }).toList(),
            ),
    );
  }
}

class MediaView extends StatelessWidget {
  const MediaView({super.key, required this.controller});

  final RelayController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final items = controller.media;

    return _PageFrame(
      eyebrow: 'SHARED ITEMS',
      title: 'Media & Docs',
      subtitle: 'Demo gallery representing files shared in local conversations (replaces the old Camera stub).',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final int cols = constraints.maxWidth >= 680 ? 3 : 2;
          const double gap = 12;
          final double cardWidth = (constraints.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: items.map((item) {
              return SizedBox(
                width: cardWidth,
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 82,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Color(item.accentHex).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            item.iconCode,
                            size: 32,
                            color: Color(item.accentHex),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item.typeLabel} · ${item.dateLabel}',
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'From ${item.fromChat}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class SettingsView extends StatelessWidget {
  const SettingsView({super.key, required this.controller});

  final RelayController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bool isDark = controller.themeMode == ThemeMode.dark;

    return _PageFrame(
      eyebrow: 'PREFERENCES',
      title: 'Settings & Disclaimer',
      subtitle: 'All chats and preferences stay inside local browser/device storage.',
      child: Column(
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colors.outlineVariant),
            ),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: const Text('Dark theme'),
                  subtitle: const Text('Switch between light slate and dark navy surfaces.'),
                  value: isDark,
                  onChanged: (_) => controller.toggleThemeMode(),
                ),
                Divider(height: 1, color: colors.outlineVariant),
                SwitchListTile.adaptive(
                  title: const Text('Demo auto-reply'),
                  subtitle: const Text('Simulate a short local reply after sending a message.'),
                  value: controller.demoAutoReply,
                  onChanged: controller.setDemoAutoReply,
                ),
                Divider(height: 1, color: colors.outlineVariant),
                ListTile(
                  leading: const Icon(Icons.restore_rounded),
                  title: const Text('Reset demo conversations'),
                  subtitle: const Text('Restores default fictional contacts and messages.'),
                  onTap: () async {
                    await controller.resetDemoData();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Demo conversations restored')),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Practice Project Notice',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Relay is an independent Flutter UI practice project inspired by messaging apps. '
                  'It is not affiliated with, endorsed by, or connected to WhatsApp or Meta. '
                  'All contacts, status updates, calls, and messages are fictional local demo data; '
                  'no credentials, phone numbers, or messages are transmitted anywhere.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PageFrame extends StatelessWidget {
  const _PageFrame({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bool isWide = MediaQuery.sizeOf(context).width >= 840;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 36 : 16,
        vertical: isWide ? 24 : 16,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        eyebrow,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        title,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 20),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

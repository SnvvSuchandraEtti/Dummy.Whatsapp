import 'package:flutter/material.dart';

import 'screens/chats_view.dart';
import 'screens/secondary_views.dart';
import 'state/relay_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RelayApp());
}

class RelayApp extends StatefulWidget {
  const RelayApp({super.key, this.controller});

  final RelayController? controller;

  @override
  State<RelayApp> createState() => _RelayAppState();
}

class _RelayAppState extends State<RelayApp> {
  late final RelayController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? RelayController();
    _controller.loadState();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  ThemeData _buildTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    const Color seed = Color(0xFF0E7490);
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      primary: isDark ? const Color(0xFF22D3EE) : seed,
      surface: isDark ? const Color(0xFF111827) : const Color(0xFFFFFFFF),
    ).copyWith(
      surfaceContainerLow:
          isDark ? const Color(0xFF0B1120) : const Color(0xFFF1F5F9),
      outlineVariant:
          isDark ? const Color(0xFF243044) : const Color(0xFFE2E8F0),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surfaceContainerLow,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor:
            isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        indicatorColor: seed.withValues(alpha: isDark ? 0.3 : 0.14),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: seed.withValues(alpha: isDark ? 0.3 : 0.14),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Relay — Messaging UI Demo',
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          themeMode: _controller.themeMode,
          home: RelayShell(controller: _controller),
        );
      },
    );
  }
}

class RelayShell extends StatefulWidget {
  const RelayShell({super.key, required this.controller});

  final RelayController controller;

  @override
  State<RelayShell> createState() => _RelayShellState();
}

class _RelayShellState extends State<RelayShell> {
  int _section = 0;

  Future<void> _showNewGroupDialog() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (ctx) => _NewGroupDialog(
        onCreate: widget.controller.createGroup,
      ),
    );
    if (created == true && mounted) {
      setState(() => _section = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bool isWide = MediaQuery.sizeOf(context).width >= 840;
    final int unread = widget.controller.totalUnreadCount;
    final bool isDark = widget.controller.themeMode == ThemeMode.dark;

    Widget buildBody() {
      return switch (_section) {
        0 => ChatsView(
            controller: widget.controller,
            isSplitPane: isWide,
            onOpenNewGroup: _showNewGroupDialog,
          ),
        1 => UpdatesView(controller: widget.controller),
        2 => CallsView(controller: widget.controller),
        3 => StarredView(
            controller: widget.controller,
            onJumpToChat: (id) {
              widget.controller.selectConversation(id);
              setState(() => _section = 0);
            },
          ),
        4 => MediaView(controller: widget.controller),
        _ => SettingsView(controller: widget.controller),
      };
    }

    final desktopDestinations = [
      NavigationRailDestination(
        icon: Badge(
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          child: const Icon(Icons.chat_bubble_outline_rounded),
        ),
        selectedIcon: Badge(
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          child: const Icon(Icons.chat_bubble_rounded),
        ),
        label: const Text('Chats'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.donut_large_outlined),
        selectedIcon: Icon(Icons.donut_large_rounded),
        label: Text('Updates'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.call_outlined),
        selectedIcon: Icon(Icons.call_rounded),
        label: Text('Calls'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.star_outline_rounded),
        selectedIcon: Icon(Icons.star_rounded),
        label: Text('Starred'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.perm_media_outlined),
        selectedIcon: Icon(Icons.perm_media_rounded),
        label: Text('Media'),
      ),
      const NavigationRailDestination(
        icon: Icon(Icons.settings_outlined),
        selectedIcon: Icon(Icons.settings_rounded),
        label: Text('Settings'),
      ),
    ];

    // Mobile bottom bar uses top 5 primary destinations (Settings in AppBar).
    final mobileIndex = _section.clamp(0, 4);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFF0E7490),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.forum_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Relay',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Text(
                'DEMO UI',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: colors.outlineVariant),
        ),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            onPressed: widget.controller.toggleThemeMode,
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          if (!isWide)
            IconButton(
              tooltip: 'Settings & Disclaimer',
              onPressed: () => setState(() => _section = 5),
              icon: const Icon(Icons.settings_outlined),
            ),
          const SizedBox(width: 6),
        ],
      ),
      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: _section,
                  onDestinationSelected: (i) => setState(() => _section = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: desktopDestinations,
                ),
                VerticalDivider(width: 1, color: colors.outlineVariant),
                Expanded(child: buildBody()),
              ],
            )
          : buildBody(),
      bottomNavigationBar: isWide ||
              (_section == 0 && widget.controller.activeConversation != null)
          ? null
          : NavigationBar(
              selectedIndex: mobileIndex,
              onDestinationSelected: (i) => setState(() => _section = i),
              destinations: [
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    label: Text('$unread'),
                    child: const Icon(Icons.chat_bubble_outline_rounded),
                  ),
                  selectedIcon: const Icon(Icons.chat_bubble_rounded),
                  label: 'Chats',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.donut_large_outlined),
                  selectedIcon: Icon(Icons.donut_large_rounded),
                  label: 'Updates',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.call_outlined),
                  selectedIcon: Icon(Icons.call_rounded),
                  label: 'Calls',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.star_outline_rounded),
                  selectedIcon: Icon(Icons.star_rounded),
                  label: 'Starred',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.perm_media_outlined),
                  selectedIcon: Icon(Icons.perm_media_rounded),
                  label: 'Media',
                ),
              ],
            ),
    );
  }
}

class _NewGroupDialog extends StatefulWidget {
  const _NewGroupDialog({required this.onCreate});

  final String? Function(String name, String membersNote) onCreate;

  @override
  State<_NewGroupDialog> createState() => _NewGroupDialogState();
}

class _NewGroupDialogState extends State<_NewGroupDialog> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _membersCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _membersCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final err = widget.onCreate(_nameCtrl.text, _membersCtrl.text);
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New demo group'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: 'Group name',
                hintText: 'e.g. Flutter Study Notes',
                errorText: _error,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _membersCtrl,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Members note (optional)',
                hintText: 'e.g. 3 members',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Create'),
        ),
      ],
    );
  }
}

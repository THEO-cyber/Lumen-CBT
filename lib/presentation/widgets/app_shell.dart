import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/domain/enums.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/providers/session_controller.dart';
import 'package:lumen/presentation/screens/shared/language_switcher_action.dart';
import 'package:lumen/presentation/screens/shared/profile_menu_action.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';

/// One entry in an [AppShell]'s left sidebar.
class ShellDestination {
  const ShellDestination({required this.path, required this.icon, required this.label});

  final String path;
  final IconData icon;
  final String label;
}

/// The persistent desktop chrome every signed-in screen lives inside: a
/// dark sidebar for cross-section navigation, a slim content header that
/// replaces each section's own AppBar (title + the shared account
/// actions), and a bottom status bar - the combination that reads as
/// real desktop software rather than a stack of plain pages.
///
/// Wrapped around a role's routes via a go_router `ShellRoute`, so it
/// persists as [child] swaps between sections; drill-down detail screens
/// (exam detail, question editor, ...) are pushed on top of it instead,
/// deliberately taking the full window without the sidebar.
class AppShell extends ConsumerWidget {
  const AppShell({
    required this.child,
    required this.currentPath,
    required this.destinations,
    required this.brandLabel,
    this.showChangePassword = true,
    super.key,
  });

  final Widget child;
  final String currentPath;
  final List<ShellDestination> destinations;
  final String brandLabel;
  final bool showChangePassword;

  /// An exact match always wins; otherwise the longest path-prefix match
  /// wins. Plain first-match-wins would pick `/admin` for every one of
  /// its own sub-routes, since `/admin/students` starts with `/admin/`
  /// too - exact-first avoids that.
  int _selectedIndex() {
    final exact = destinations.indexWhere((d) => currentPath == d.path);
    if (exact >= 0) return exact;
    var best = -1;
    var bestLength = -1;
    for (var i = 0; i < destinations.length; i++) {
      final path = destinations[i].path;
      if (currentPath.startsWith('$path/') && path.length > bestLength) {
        best = i;
        bestLength = path.length;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _selectedIndex();
    final title = selectedIndex >= 0 ? destinations[selectedIndex].label : brandLabel;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Sidebar(destinations: destinations, selectedIndex: selectedIndex, brandLabel: brandLabel),
                Expanded(
                  child: ColoredBox(
                    color: LumenColors.background,
                    child: Column(
                      children: [
                        _ContentHeader(title: title, showChangePassword: showChangePassword),
                        Expanded(child: child),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _StatusBar(),
        ],
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.destinations, required this.selectedIndex, required this.brandLabel});

  final List<ShellDestination> destinations;
  final int selectedIndex;
  final String brandLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    final (name, roleLabel) = switch (session) {
      StaffSession(user: final u) =>
        (u.fullName, u.role == UserRole.superAdmin ? l10n.roleAdministrator : l10n.roleTeacher),
      StudentSession(account: final a) => (a.user.fullName, l10n.roleStudent),
      _ => ('', ''),
    };

    return Container(
      width: 236,
      color: LumenColors.primaryDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(LumenSpacing.sm, LumenSpacing.lg, LumenSpacing.sm, LumenSpacing.md),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(LumenRadius.sm),
                  child: Image.asset('assets/images/lumen_logo.png', width: 34, height: 34, fit: BoxFit.contain),
                ),
                const SizedBox(width: LumenSpacing.xs),
                Expanded(
                  child: Text(
                    brandLabel,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16),
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          const SizedBox(height: LumenSpacing.xs),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.xs),
              children: [
                for (var i = 0; i < destinations.length; i++)
                  _SidebarItem(destination: destinations[i], selected: i == selectedIndex),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          Padding(
            padding: const EdgeInsets.all(LumenSpacing.sm),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.white24,
                  foregroundColor: Colors.white,
                  child: Text(
                    name.isEmpty ? '?' : name.trim()[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                ),
                const SizedBox(width: LumenSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        roleLabel,
                        style: const TextStyle(color: Colors.white60, fontSize: 11),
                      ),
                    ],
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

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.destination, required this.selected});

  final ShellDestination destination;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? Colors.white.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(LumenRadius.sm),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(LumenRadius.sm),
          child: InkWell(
            borderRadius: BorderRadius.circular(LumenRadius.sm),
            onTap: selected ? null : () => context.go(destination.path),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.sm, vertical: 12),
              child: Row(
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    style: const TextStyle(),
                    child: Icon(destination.icon, size: 20, color: selected ? LumenColors.accentGold : Colors.white70),
                  ),
                  const SizedBox(width: LumenSpacing.sm),
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 220),
                      style: TextStyle(
                        color: selected ? Colors.white : Colors.white70,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13.5,
                      ),
                      child: Text(destination.label),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContentHeader extends StatelessWidget {
  const _ContentHeader({required this.title, required this.showChangePassword});

  final String title;
  final bool showChangePassword;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.lg),
      decoration: const BoxDecoration(
        color: LumenColors.surface,
        border: Border(bottom: BorderSide(color: LumenColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.headlineSmall, overflow: TextOverflow.ellipsis),
          ),
          const LanguageSwitcherAction(),
          const SizedBox(width: LumenSpacing.xs),
          ProfileMenuAction(showChangePassword: showChangePassword),
        ],
      ),
    );
  }
}

class _StatusBar extends ConsumerWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final session = ref.watch(sessionProvider);
    final who = switch (session) {
      StaffSession(user: final u) => u.fullName,
      StudentSession(account: final a) => a.user.fullName,
      _ => '',
    };
    return Container(
      height: 28,
      color: const Color(0xFF201B4D),
      padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.sm),
      child: Row(
        children: [
          const Icon(Icons.bolt_rounded, size: 13, color: LumenColors.accentGold),
          const SizedBox(width: 4),
          const Text('Lumen CBT', style: TextStyle(color: Colors.white70, fontSize: 11.5)),
          const SizedBox(width: 4),
          const Text('v1.0.0', style: TextStyle(color: Colors.white38, fontSize: 11)),
          const Spacer(),
          if (who.isNotEmpty) Text(who, style: const TextStyle(color: Colors.white70, fontSize: 11.5)),
          const SizedBox(width: 4),
          Text(l10n.splashPoweredBy, style: const TextStyle(color: Colors.white38, fontSize: 11)),
        ],
      ),
    );
  }
}

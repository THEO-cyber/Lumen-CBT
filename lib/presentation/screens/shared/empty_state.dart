import 'package:flutter/material.dart';

import 'package:lumen/presentation/theme/lumen_theme.dart';

/// A consistent "nothing to show" placeholder - an icon above a message -
/// used wherever a list, tab, or report has no data yet. Replaces the
/// plain centered text that used to appear on its own in every such
/// screen with something that reads as designed rather than missing.
class EmptyState extends StatelessWidget {
  const EmptyState({required this.icon, required this.message, super.key});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(LumenSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: LumenColors.textSecondary.withValues(alpha: 0.45)),
            const SizedBox(height: LumenSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: LumenColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

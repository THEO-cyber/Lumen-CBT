import 'package:flutter/material.dart';

import 'package:lumen/presentation/theme/lumen_theme.dart';

/// A colorful gradient banner used at the top of every dashboard, in place
/// of a plain "Welcome, X" heading on a flat background.
class LumenHeroHeader extends StatelessWidget {
  const LumenHeroHeader({
    required this.title,
    this.subtitle,
    this.icon = Icons.school_rounded,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LumenSpacing.md),
      decoration: BoxDecoration(
        gradient: LumenGradients.hero,
        borderRadius: BorderRadius.circular(LumenRadius.lg),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(LumenRadius.md),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(width: LumenSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'package:lumen/presentation/theme/lumen_theme.dart';

/// A small KPI tile - icon, big value, label - used on the admin/teacher
/// dashboards and the Statistics page so real numbers replace what used
/// to be another row of navigation shortcuts.
class StatTile extends StatelessWidget {
  const StatTile({
    required this.icon,
    required this.value,
    required this.label,
    this.color = LumenColors.primary,
    super.key,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LumenSpacing.md),
      decoration: BoxDecoration(
        color: LumenColors.surface,
        borderRadius: BorderRadius.circular(LumenRadius.md),
        border: Border.all(color: LumenColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: LumenSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: LumenColors.textPrimary),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: LumenColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

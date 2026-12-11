import 'package:flutter/material.dart';

import '../theme/lumen_theme.dart';

/// Visual treatment for [LumenBackground]. Kept as an enum (rather than a
/// single fixed look) so new full-screen contexts can opt into a different
/// gradient without touching the widget itself.
enum LumenBackgroundVariant {
  /// Deep indigo-to-violet wash used behind auth-style screens (login,
  /// setup wizard, change password) where the form sits in a centered card.
  hero,
}

/// A full-bleed decorative background: a gradient wash plus a few soft,
/// blurred color blobs and faint academic icon motifs (book, graduation
/// cap, light bulb — fitting for "Lumen"). Replaces plain flat-white
/// backgrounds on first-impression screens so the app reads as considered
/// and "inspiring" rather than a bare local utility.
///
/// No photographic assets are used: everything here is drawn with gradients
/// and icons so it never depends on bundling or licensing real images.
class LumenBackground extends StatelessWidget {
  const LumenBackground({
    super.key,
    required this.child,
    this.variant = LumenBackgroundVariant.hero,
  });

  final Widget child;
  final LumenBackgroundVariant variant;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(decoration: BoxDecoration(gradient: LumenGradients.hero)),
        const Positioned(top: -90, left: -70, child: _Blob(size: 320, color: LumenColors.accentViolet)),
        const Positioned(bottom: -110, right: -90, child: _Blob(size: 380, color: LumenColors.accentGold)),
        const Positioned(top: 140, right: -60, child: _Blob(size: 220, color: LumenColors.accentTeal)),
        const Positioned(top: 60, right: 90, child: _MotifIcon(icon: Icons.menu_book_rounded, size: 72, angle: -0.18)),
        const Positioned(bottom: 90, left: 70, child: _MotifIcon(icon: Icons.school_rounded, size: 84, angle: 0.15)),
        const Positioned(top: 260, left: 40, child: _MotifIcon(icon: Icons.emoji_objects_rounded, size: 56, angle: 0.1)),
        const Positioned(bottom: 220, right: 160, child: _MotifIcon(icon: Icons.edit_note_rounded, size: 60, angle: -0.12)),
        child,
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.35), color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

class _MotifIcon extends StatelessWidget {
  const _MotifIcon({required this.icon, required this.size, required this.angle});

  final IconData icon;
  final double size;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: angle,
        child: Icon(icon, size: size, color: Colors.white.withValues(alpha: 0.10)),
      ),
    );
  }
}

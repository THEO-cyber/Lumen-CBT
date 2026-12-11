import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lumen/domain/gamification/daily_quote.dart';
import 'package:lumen/l10n/app_localizations.dart';
import 'package:lumen/presentation/router/app_router.dart';
import 'package:lumen/presentation/theme/lumen_theme.dart';
import 'package:lumen/presentation/widgets/lumen_background.dart';

/// The very first screen shown on every launch: an animated logo reveal
/// over [LumenBackground], a motivational quote picked fresh each time
/// (FR-UX: "changes every time the app is open" - [DailyQuote.random],
/// not the dashboard's once-a-day [DailyQuote.forDate]), and a "Continue"
/// button that only appears once the entrance animation settles, which
/// then routes on to setup or login per [needsSetupProvider].
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _pulseController;
  late final AnimationController _exitController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _quoteOpacity;
  late final Animation<double> _quoteSlide;
  late final Animation<double> _glowScale;
  late final Animation<double> _exitFade;
  late final Animation<double> _exitScale;
  bool _showContinue = false;
  bool _exiting = false;
  late final String _quote;

  @override
  void initState() {
    super.initState();
    _quote = DailyQuote.random();

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack)),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.35, curve: Curves.easeOut)),
    );
    _titleOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.65, curve: Curves.easeOut)),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.65, curve: Curves.easeOutCubic)),
    );
    _quoteOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.55, 0.95, curve: Curves.easeOut)),
    );
    _quoteSlide = Tween<double>(begin: 14, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.55, 0.95, curve: Curves.easeOutCubic)),
    );

    // A slow, continuous "breathing" glow behind the logo so the screen
    // still feels alive while the student waits, rather than freezing
    // the instant the entrance animation finishes.
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
    _glowScale = Tween<double>(begin: 0.92, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // A short fade+shrink played out before handing off to '/setup' or
    // '/login', so the move away from the splash reads as one continuous
    // motion instead of an abrupt cut.
    _exitController = AnimationController(vsync: this, duration: const Duration(milliseconds: 320));
    _exitFade = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _exitController, curve: Curves.easeIn));
    _exitScale = Tween<double>(begin: 1.0, end: 0.96).animate(CurvedAnimation(parent: _exitController, curve: Curves.easeIn));

    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _showContinue = true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _pulseController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_exiting) return;
    setState(() => _exiting = true);
    await _exitController.forward();
    if (!mounted) return;
    final needsSetup = ref.read(needsSetupProvider);
    context.go(needsSetup ? '/setup' : '/login');
  }

  Widget _logoLockup(AppLocalizations l10n) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: Listenable.merge([_controller, _pulseController]),
          builder: (context, child) => Opacity(
            opacity: _logoOpacity.value,
            child: Transform.scale(
              scale: _logoScale.value * (_controller.isCompleted ? _glowScale.value : 1.0),
              child: child,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) => Container(
                  width: 190 + (_glowScale.value - 0.92) * 120,
                  height: 190 + (_glowScale.value - 0.92) * 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        LumenColors.accentGold.withValues(alpha: 0.28),
                        LumenColors.accentGold.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                width: 148,
                height: 148,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(LumenRadius.xl),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(LumenRadius.lg),
                  child: Image.asset('assets/images/lumen_logo.png', fit: BoxFit.contain),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: LumenSpacing.lg),
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Opacity(
            opacity: _titleOpacity.value,
            child: SlideTransition(position: _titleSlide, child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Lumen CBT',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
              ),
              const SizedBox(height: LumenSpacing.xs),
              Text(
                l10n.splashTagline,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontSize: 15,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quoteCard() {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _quoteOpacity.value,
        child: Transform.translate(offset: Offset(0, _quoteSlide.value), child: child),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.md, vertical: LumenSpacing.sm),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(LumenRadius.md),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.format_quote_rounded, color: Colors.white70, size: 22),
              const SizedBox(height: 4),
              Text(
                _quote,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontStyle: FontStyle.italic,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _continueArea(AppLocalizations l10n) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: _showContinue
          ? FilledButton.icon(
              key: const ValueKey('continue'),
              onPressed: _continue,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: LumenColors.primaryDark,
                padding: const EdgeInsets.symmetric(horizontal: LumenSpacing.lg, vertical: LumenSpacing.sm),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(LumenRadius.sm)),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(l10n.splashContinueButton),
            )
          : const SizedBox(
              key: ValueKey('loading'),
              height: 36,
              width: 36,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white70),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: LumenBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _exitController,
            builder: (context, child) => Opacity(
              opacity: _exitFade.value,
              child: Transform.scale(scale: _exitScale.value, child: child),
            ),
            // A LayoutBuilder + minHeight-constrained column (rather than
            // Spacers) so a window short enough to not fit everything
            // scrolls instead of overflowing (this is what FlexFlutter's
            // own test surface hits, and a user can resize the window
            // just as small).
            child: Padding(
              padding: const EdgeInsets.all(LumenSpacing.lg),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _logoLockup(l10n),
                        _quoteCard(),
                        _continueArea(l10n),
                        Text(
                          l10n.splashPoweredBy,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12, letterSpacing: 0.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

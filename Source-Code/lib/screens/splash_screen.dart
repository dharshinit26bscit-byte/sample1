import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Animated splash screen for Polliva with gradient background,
/// custom logo animation, and creative welcome message.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onComplete,
    this.duration = const Duration(milliseconds: 2800),
  });

  final VoidCallback onComplete;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _messageOpacity;
  late final Animation<Offset> _messageSlide;
  late final Animation<double> _progressValue;
  late final Animation<double> _pulseScale;

  bool _didComplete = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _logoScale = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.40, curve: Curves.easeOutBack),
    );
    _logoOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.25, curve: Curves.easeIn),
    );

    _titleOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.22, 0.50, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.22, 0.52, curve: Curves.easeOutCubic),
      ),
    );

    _messageOpacity = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.38, 0.68, curve: Curves.easeOut),
    );
    _messageSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.38, 0.70, curve: Curves.easeOutCubic),
      ),
    );

    _progressValue = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.15, 0.96, curve: Curves.easeInOutCubic),
    );

    _pulseScale = Tween<double>(begin: 0.96, end: 1.06).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _introController.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_didComplete && mounted) {
        _didComplete = true;
        widget.onComplete();
      }
    });

    _introController.forward();
  }

  @override
  void dispose() {
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _skip() {
    if (_didComplete) return;
    _didComplete = true;
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _skip,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PollivaColors.deepViolet,
                PollivaColors.royalPurple,
                PollivaColors.vividViolet,
                PollivaColors.electricBlue,
              ],
              stops: [0.0, 0.35, 0.68, 1.0],
            ),
          ),
          child: Stack(
            children: [
              const _AmbientOrbs(),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),
                      FadeTransition(
                        opacity: _logoOpacity,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: ScaleTransition(
                            scale: _pulseScale,
                            child: const _PollivaLogoMark(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      SlideTransition(
                        position: _titleSlide,
                        child: FadeTransition(
                          opacity: _titleOpacity,
                          child: Column(
                            children: [
                              const Text(
                                'Polliva',
                                style: TextStyle(
                                  color: PollivaColors.pureWhite,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.8,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: PollivaColors.pureWhite.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: PollivaColors.pureWhite.withValues(alpha: 0.28),
                                  ),
                                ),
                                child: const Text(
                                  'EVERY VOICE SHAPES THE MOMENT',
                                  style: TextStyle(
                                    color: PollivaColors.pureWhite,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      SlideTransition(
                        position: _messageSlide,
                        child: FadeTransition(
                          opacity: _messageOpacity,
                          child: Text(
                            'Welcome to Polliva — where quick polls\nspark clear, collective decisions.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: PollivaColors.pureWhite.withValues(alpha: 0.9),
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 3),
                      AnimatedBuilder(
                        animation: _progressValue,
                        builder: (context, _) {
                          return Column(
                            children: [
                              SizedBox(
                                width: 170,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: _progressValue.value,
                                    minHeight: 5,
                                    backgroundColor:
                                        PollivaColors.pureWhite.withValues(alpha: 0.2),
                                    valueColor: const AlwaysStoppedAnimation<Color>(
                                      PollivaColors.pureWhite,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Tap anywhere to continue',
                                style: TextStyle(
                                  color: PollivaColors.pureWhite.withValues(alpha: 0.65),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PollivaLogoMark extends StatelessWidget {
  const _PollivaLogoMark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: PollivaColors.pureWhite.withValues(alpha: 0.14),
        border: Border.all(
          color: PollivaColors.pureWhite.withValues(alpha: 0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: PollivaColors.deepViolet.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: PollivaColors.pureWhite,
        ),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _LogoBar(
                height: 22,
                color: PollivaColors.electricBlue,
              ),
              const SizedBox(width: 5),
              _LogoBar(
                height: 36,
                color: PollivaColors.royalPurple,
              ),
              const SizedBox(width: 5),
              _LogoBar(
                height: 28,
                color: PollivaColors.vividViolet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LogoBar extends StatelessWidget {
  const _LogoBar({required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

class _AmbientOrbs extends StatelessWidget {
  const _AmbientOrbs();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -70,
          right: -50,
          child: Container(
            width: 240,
            height: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  PollivaColors.skyBlue.withValues(alpha: 0.35),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -90,
          left: -60,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  PollivaColors.pureWhite.withValues(alpha: 0.16),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

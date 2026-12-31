import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../widgets/splitra_logo.dart';

/// Animated launch screen displaying the Splitra logo, name, tagline,
/// and smooth loading indicator before transitioning to onboarding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = AppConstants.splashDuration,
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _pulseController;
  late final AnimationController _progressController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _loaderFade;

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _logoScale = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    );
    _logoFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
    );
    _titleFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.28, 0.72, curve: Curves.easeOut),
    );
    _titleSlide = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.28, 0.72, curve: Curves.easeOutCubic),
      ),
    );
    _taglineFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.48, 0.9, curve: Curves.easeOut),
    );
    _taglineSlide = Tween<Offset>(
      begin: const Offset(0, 0.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.48, 0.9, curve: Curves.easeOutCubic),
      ),
    );
    _loaderFade = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.62, 1.0, curve: Curves.easeOut),
    );

    _entranceController.forward();
    _progressController.forward();

    _navigationTimer = Timer(widget.duration, () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _entranceController.dispose();
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 360;
    final logoSize = isCompact ? 80.0 : 96.0;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryDeep,
              AppColors.primarySeed,
              Color(0xFF0E8F85),
            ],
            stops: [0.0, 0.58, 1.0],
          ),
        ),
        child: Stack(
          children: [
            // Soft ambient decorative circles.
            Positioned(
              top: -size.width * 0.25,
              right: -size.width * 0.2,
              child: _AmbientGlowCircle(
                diameter: size.width * 0.85,
                color: AppColors.secondary.withValues(alpha: 0.22),
              ),
            ),
            Positioned(
              bottom: -size.width * 0.28,
              left: -size.width * 0.22,
              child: _AmbientGlowCircle(
                diameter: size.width * 0.9,
                color: AppColors.accent.withValues(alpha: 0.14),
              ),
            ),

            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.xxl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Animated logo with pulsing halo ring.
                      AnimatedBuilder(
                        animation: Listenable.merge([
                          _entranceController,
                          _pulseController,
                        ]),
                        builder: (context, child) {
                          final haloScale = 1.0 + (_pulseController.value * 0.16);
                          final haloOpacity =
                              0.26 - (_pulseController.value * 0.14);
                          return Opacity(
                            opacity: _logoFade.value.clamp(0.0, 1.0),
                            child: Transform.scale(
                              scale: _logoScale.value,
                              child: SizedBox(
                                width: logoSize * 1.48,
                                height: logoSize * 1.48,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Transform.scale(
                                      scale: haloScale,
                                      child: Container(
                                        width: logoSize * 1.18,
                                        height: logoSize * 1.18,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: haloOpacity,
                                            ),
                                            width: 2,
                                          ),
                                          color: Colors.white.withValues(
                                            alpha: haloOpacity * 0.35,
                                          ),
                                        ),
                                      ),
                                    ),
                                    child!,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        child: SplitraLogo(size: logoSize, onDark: true),
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // Animated app name.
                      SlideTransition(
                        position: _titleSlide,
                        child: FadeTransition(
                          opacity: _titleFade,
                          child: Text(
                            AppConstants.appName,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isCompact ? 34 : 40,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.sm),

                      // Animated tagline.
                      SlideTransition(
                        position: _taglineSlide,
                        child: FadeTransition(
                          opacity: _taglineFade,
                          child: Text(
                            AppConstants.appTagline,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: isCompact ? 14 : 16,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: AppSpacing.xxxl + 12),

                      // Smooth animated progress bar and pulsing dots.
                      FadeTransition(
                        opacity: _loaderFade,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _AnimatedLoadingBar(
                              progress: _progressController,
                              width: isCompact ? 156 : 196,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _PulsingDots(animation: _pulseController),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              AppStrings.splashInitializing,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Subtle version footer.
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.lg,
              child: SafeArea(
                top: false,
                child: FadeTransition(
                  opacity: _loaderFade,
                  child: Text(
                    'v${AppConstants.appVersion}',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.56),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmbientGlowCircle extends StatelessWidget {
  const _AmbientGlowCircle({
    required this.diameter,
    required this.color,
  });

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _AnimatedLoadingBar extends StatelessWidget {
  const _AnimatedLoadingBar({
    required this.progress,
    required this.width,
  });

  final Animation<double> progress;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 5,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final value = Curves.easeInOutCubic.transform(progress.value);
          return FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value.clamp(0.06, 1.0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: const LinearGradient(
                  colors: [Colors.white, Color(0xFFFDE68A)],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PulsingDots extends StatelessWidget {
  const _PulsingDots({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final offset = (animation.value + index * 0.33) % 1.0;
            final strength = 1.0 - (offset - 0.5).abs() * 2;
            final dotScale = 0.72 + strength * 0.42;
            final dotOpacity = 0.38 + strength * 0.62;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.scale(
                scale: dotScale,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: dotOpacity),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

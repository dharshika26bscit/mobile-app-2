import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../widgets/app_button.dart';
import '../../widgets/onboarding_illustrations.dart';
import '../../widgets/splitra_logo.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.badge,
    required this.title,
    required this.body,
    required this.accentColor,
    required this.illustrationBuilder,
  });

  final String badge;
  final String title;
  final String body;
  final Color accentColor;
  final Widget Function(double size) illustrationBuilder;
}

/// Three-screen introductory onboarding flow highlighting Splitra's core features:
/// manage shared expenses, track contributions, and get instant updates.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onComplete,
  });

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static final List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      badge: AppStrings.onboardingBadge1,
      title: AppStrings.onboardingTitle1,
      body: AppStrings.onboardingBody1,
      accentColor: AppColors.primarySeed,
      illustrationBuilder: (size) => SharedExpensesIllustration(size: size),
    ),
    _OnboardingSlideData(
      badge: AppStrings.onboardingBadge2,
      title: AppStrings.onboardingTitle2,
      body: AppStrings.onboardingBody2,
      accentColor: AppColors.travel,
      illustrationBuilder: (size) => TrackContributionsIllustration(size: size),
    ),
    _OnboardingSlideData(
      badge: AppStrings.onboardingBadge3,
      title: AppStrings.onboardingTitle3,
      body: AppStrings.onboardingBody3,
      accentColor: AppColors.settled,
      illustrationBuilder: (size) => InstantUpdatesIllustration(size: size),
    ),
  ];

  bool get _isFirstPage => _currentPage == 0;
  bool get _isLastPage => _currentPage == _slides.length - 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleNext() {
    if (_isLastPage) {
      widget.onComplete();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
    );
  }

  void _handleBack() {
    if (_isFirstPage) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final horizontalPadding = Responsive.horizontalPadding(context);

    return Scaffold(
      body: SafeArea(
        child: ResponsiveContainer(
          maxWidth: 540,
          child: Column(
            children: [
              // Header with compact brand logo and Skip option.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  AppSpacing.md,
                  horizontalPadding,
                  AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    const SplitraLogo(size: 36, onDark: false, showShadow: false),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    AnimatedOpacity(
                      opacity: _isLastPage ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: IgnorePointer(
                        ignoring: _isLastPage,
                        child: TextButton(
                          onPressed: widget.onComplete,
                          child: const Text(AppStrings.onboardingSkip),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Swipeable three feature pages.
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    return _OnboardingSlide(
                      slide: _slides[index],
                      horizontalPadding: horizontalPadding,
                    );
                  },
                ),
              ),

              // Page indicator dots and navigation buttons.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  AppSpacing.sm,
                  horizontalPadding,
                  AppSpacing.xl,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (index) {
                        final isActive = index == _currentPage;
                        final activeColor = _slides[_currentPage].accentColor;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive
                                ? activeColor
                                : colors.outlineVariant,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Row(
                      children: [
                        if (!_isFirstPage) ...[
                          IconButton.outlined(
                            tooltip: AppStrings.onboardingBack,
                            onPressed: _handleBack,
                            icon: const Icon(Icons.arrow_back_rounded),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(50, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMd,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                        ],
                        Expanded(
                          child: AppButton(
                            label: _isLastPage
                                ? AppStrings.onboardingGetStarted
                                : AppStrings.onboardingNext,
                            icon: _isLastPage
                                ? Icons.arrow_forward_rounded
                                : Icons.chevron_right_rounded,
                            expand: true,
                            onPressed: _handleNext,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.slide,
    required this.horizontalPadding,
  });

  final _OnboardingSlideData slide;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final screenSize = MediaQuery.sizeOf(context);
    final compact = screenSize.height < 640 || screenSize.width < 360;
    final illustrationSize = compact ? 228.0 : 272.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppSpacing.md,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: compact ? AppSpacing.xs : AppSpacing.lg),
          slide.illustrationBuilder(illustrationSize),
          SizedBox(height: compact ? AppSpacing.lg : AppSpacing.xxl),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: slide.accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            ),
            child: Text(
              slide.badge,
              style: theme.textTheme.labelSmall?.copyWith(
                color: slide.accentColor,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Text(
              slide.body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

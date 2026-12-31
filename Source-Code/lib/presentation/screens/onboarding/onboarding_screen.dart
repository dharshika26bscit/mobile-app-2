import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../widgets/app_button.dart';
import '../../widgets/splitra_logo.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.icon,
    required this.title,
    required this.body,
    required this.accentColor,
    required this.secondaryIcon,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color accentColor;
  final IconData secondaryIcon;
}

/// Introductory onboarding flow shown automatically after the splash screen.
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

  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      icon: Icons.groups_rounded,
      secondaryIcon: Icons.receipt_long_rounded,
      title: AppStrings.onboardingTitle1,
      body: AppStrings.onboardingBody1,
      accentColor: AppColors.primarySeed,
    ),
    _OnboardingSlideData(
      icon: Icons.pie_chart_rounded,
      secondaryIcon: Icons.insights_rounded,
      title: AppStrings.onboardingTitle2,
      body: AppStrings.onboardingBody2,
      accentColor: AppColors.travel,
    ),
    _OnboardingSlideData(
      icon: Icons.check_circle_rounded,
      secondaryIcon: Icons.handshake_rounded,
      title: AppStrings.onboardingTitle3,
      body: AppStrings.onboardingBody3,
      accentColor: AppColors.settled,
    ),
  ];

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
              // Header with compact brand logo and Skip button.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  AppSpacing.md,
                  horizontalPadding,
                  AppSpacing.sm,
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
                    TextButton(
                      onPressed: widget.onComplete,
                      child: const Text(AppStrings.onboardingSkip),
                    ),
                  ],
                ),
              ),

              // Swipeable onboarding pages.
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return _OnboardingSlide(
                      slide: slide,
                      horizontalPadding: horizontalPadding,
                    );
                  },
                ),
              ),

              // Bottom indicator dots + primary action button.
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  AppSpacing.md,
                  horizontalPadding,
                  AppSpacing.xl,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_slides.length, (index) {
                        final isActive = index == _currentPage;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: isActive ? 28 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isActive
                                ? colors.primary
                                : colors.outlineVariant,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      label: _isLastPage
                          ? AppStrings.onboardingGetStarted
                          : AppStrings.onboardingNext,
                      icon: _isLastPage
                          ? Icons.arrow_forward_rounded
                          : Icons.chevron_right_rounded,
                      expand: true,
                      onPressed: _handleNext,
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
    final compact = MediaQuery.sizeOf(context).height < 640;
    final visualSize = compact ? 168.0 : 216.0;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: compact ? AppSpacing.md : AppSpacing.xxl),
          // Layered illustration card.
          Container(
            width: visualSize,
            height: visualSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  slide.accentColor.withValues(alpha: 0.18),
                  slide.accentColor.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: visualSize * 0.64,
                  height: visualSize * 0.64,
                  decoration: BoxDecoration(
                    color: slide.accentColor,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl + 8),
                    boxShadow: [
                      BoxShadow(
                        color: slide.accentColor.withValues(alpha: 0.28),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Icon(
                    slide.icon,
                    size: compact ? 52 : 64,
                    color: Colors.white,
                  ),
                ),
                Positioned(
                  right: visualSize * 0.06,
                  bottom: visualSize * 0.1,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm + 2),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      slide.secondaryIcon,
                      size: 22,
                      color: slide.accentColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? AppSpacing.xl : AppSpacing.xxxl),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            slide.body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

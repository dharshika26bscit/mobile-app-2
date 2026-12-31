import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/app.dart';
import 'package:splitra/core/constants/app_constants.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/presentation/screens/auth/login_screen.dart';
import 'package:splitra/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:splitra/presentation/screens/splash/splash_screen.dart';
import 'package:splitra/presentation/widgets/splitra_logo.dart';

void main() {
  testWidgets(
      'Splash screen renders logo, app name, tagline and auto-navigates to onboarding',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const SplitraApp(splashDuration: Duration(milliseconds: 800)),
    );

    // Advance past entrance animations while still on splash.
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(SplitraLogo), findsOneWidget);
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text('Share expenses, stay connected'), findsOneWidget);

    // Advance past splash duration and allow transition to finish.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text(AppStrings.onboardingTitle1), findsOneWidget);

    // Navigate through onboarding slides and enter main shell.
    await tester.tap(find.text(AppStrings.onboardingNext));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.onboardingTitle2), findsOneWidget);

    await tester.tap(find.text(AppStrings.onboardingNext));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.onboardingTitle3), findsOneWidget);

    await tester.tap(find.text(AppStrings.onboardingGetStarted));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Splash and onboarding render without overflow on compact screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const SplitraApp(splashDuration: Duration(milliseconds: 600)),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OnboardingScreen), findsOneWidget);

    // Skip directly to login screen.
    await tester.tap(find.text(AppStrings.onboardingSkip));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

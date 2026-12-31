import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:splitra/core/constants/app_strings.dart';
import 'package:splitra/core/theme/app_theme.dart';
import 'package:splitra/presentation/screens/auth/login_screen.dart';
import 'package:splitra/presentation/screens/auth/register_screen.dart';

void main() {
  testWidgets(
      'LoginScreen validates form, toggles password visibility, and sends reset link',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? signedInEmail;
    var openedRegister = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: LoginScreen(
          onAuthenticated: ({required name, required email}) {
            signedInEmail = email;
          },
          onOpenRegister: () => openedRegister = true,
        ),
      ),
    );

    // Submit empty form to trigger validation errors.
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.signInCta));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your email address'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);

    // Toggle password visibility on and off.
    EditableText passwordEditable() => tester.widget<EditableText>(
          find.descendant(
            of: find.byType(TextFormField).at(1),
            matching: find.byType(EditableText),
          ),
        );
    expect(passwordEditable().obscureText, isTrue);
    await tester.tap(find.byTooltip(AppStrings.showPasswordTooltip));
    await tester.pumpAndSettle();
    expect(passwordEditable().obscureText, isFalse);

    // Open Forgot Password sheet and submit valid email.
    await tester.tap(find.text(AppStrings.forgotPassword));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.forgotPasswordTitle), findsOneWidget);

    await tester.enterText(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextFormField),
      ),
      'alex@splitra.app',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.sendResetLinkCta),
    );
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.resetSentTitle), findsOneWidget);

    await tester.tap(find.text(AppStrings.backToSignIn));
    await tester.pumpAndSettle();

    // Sign in with valid credentials.
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'alex@splitra.app',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Splitra1',
    );
    await tester.tap(find.widgetWithText(FilledButton, AppStrings.signInCta));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(signedInEmail, 'alex@splitra.app');

    // Switch to register screen callback.
    await tester.tap(find.text(AppStrings.createAccountCta));
    expect(openedRegister, isTrue);
  });

  testWidgets(
      'RegisterScreen checks confirm password match and handles compact screens',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    String? registeredName;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: RegisterScreen(
          onAuthenticated: ({required name, required email}) {
            registeredName = name;
          },
          onOpenLogin: () {},
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Dharshika');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'dharshika@splitra.app',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'Splitra@2026');
    await tester.enterText(find.byType(TextFormField).at(3), 'Mismatch1');
    await tester.pumpAndSettle();

    expect(find.text('Strong password'), findsOneWidget);

    await tester.ensureVisible(
      find.widgetWithText(FilledButton, AppStrings.createAccountCta),
    );
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.createAccountCta),
    );
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(3), 'Splitra@2026');
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, AppStrings.createAccountCta),
    );
    await tester.tap(
      find.widgetWithText(FilledButton, AppStrings.createAccountCta),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(registeredName, 'Dharshika');
    expect(tester.takeException(), isNull);
  });
}

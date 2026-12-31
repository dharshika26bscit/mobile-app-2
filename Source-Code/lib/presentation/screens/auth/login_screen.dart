import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../widgets/app_card.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/forgot_password_sheet.dart';
import '../../widgets/splitra_logo.dart';
import '../../widgets/theme_switcher_button.dart';

/// Clean, responsive sign-in screen with email/password validation,
/// show/hide password toggle, and forgot-password flow.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onAuthenticated,
    required this.onOpenRegister,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  final void Function({required String name, required String email})
      onAuthenticated;
  final VoidCallback onOpenRegister;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;

    final email = _emailController.text.trim();
    final rawName = email.split('@').first;
    final displayName = rawName.isEmpty
        ? AppConstants.appName
        : '${rawName[0].toUpperCase()}${rawName.substring(1)}';

    setState(() => _submitting = false);
    widget.onAuthenticated(name: displayName, email: email);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final horizontalPadding = Responsive.horizontalPadding(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: AppSpacing.xl,
            ),
            child: ResponsiveContainer(
              maxWidth: 460,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.onThemeModeChanged != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: ThemeSwitcherButton(
                        themeMode: widget.themeMode,
                        onThemeModeChanged: widget.onThemeModeChanged!,
                        compact: true,
                      ),
                    ),
                  const Center(
                    child: SplitraLogo(size: 64, onDark: false),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.loginTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.loginSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Form(
                      key: _formKey,
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AuthTextField(
                              controller: _emailController,
                              label: AppStrings.emailLabel,
                              hint: AppStrings.emailHint,
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              validator: Validators.validateEmail,
                              enabled: !_submitting,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AuthTextField(
                              controller: _passwordController,
                              label: AppStrings.passwordLabel,
                              hint: AppStrings.passwordHint,
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.password],
                              validator: Validators.validateLoginPassword,
                              enabled: !_submitting,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _submitting
                                    ? null
                                    : () => ForgotPasswordSheet.show(
                                          context,
                                          initialEmail:
                                              _emailController.text.trim(),
                                        ),
                                child: const Text(AppStrings.forgotPassword),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            FilledButton(
                              onPressed: _submitting ? null : _submit,
                              child: _submitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(AppStrings.signInCta),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        AppStrings.noAccountPrompt,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: _submitting ? null : widget.onOpenRegister,
                        child: const Text(AppStrings.createAccountCta),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.localAuthNote,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

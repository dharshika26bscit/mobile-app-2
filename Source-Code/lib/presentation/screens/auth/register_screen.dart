import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/failures.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/validators.dart';
import '../../../di/service_locator.dart';
import '../../widgets/app_card.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/splitra_logo.dart';
import '../../widgets/theme_switcher_button.dart';

/// Clean, responsive registration screen with full name, email, password,
/// confirm password validation, strength indicator, and visibility toggles.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onAuthenticated,
    required this.onOpenLogin,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  final void Function({required String name, required String email})
      onAuthenticated;
  final VoidCallback onOpenLogin;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  int _passwordStrength = 0;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onPasswordChanged(String value) {
    final score = Validators.passwordStrength(value);
    if (score != _passwordStrength) {
      setState(() => _passwordStrength = score);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    final auth = ServiceLocator.instance.authRepository;
    try {
      if (!auth.isCloudEnabled) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
      final user = await auth.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;
      setState(() => _submitting = false);
      widget.onAuthenticated(name: user.name, email: user.email);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = ErrorMapper.toUserMessage(error);
      });
    }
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
                    child: SplitraLogo(size: 56, onDark: false),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppStrings.registerTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppStrings.registerSubtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Form(
                      key: _formKey,
                      child: AutofillGroup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AuthTextField(
                              controller: _nameController,
                              label: AppStrings.fullNameLabel,
                              hint: AppStrings.fullNameHint,
                              prefixIcon: Icons.person_outline_rounded,
                              keyboardType: TextInputType.name,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.name],
                              validator: Validators.validateName,
                              enabled: !_submitting,
                            ),
                            const SizedBox(height: AppSpacing.md),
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
                            const SizedBox(height: AppSpacing.md),
                            AuthTextField(
                              controller: _passwordController,
                              label: AppStrings.passwordLabel,
                              hint: AppStrings.createPasswordHint,
                              prefixIcon: Icons.lock_outline_rounded,
                              isPassword: true,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.newPassword],
                              validator: Validators.validatePassword,
                              onChanged: _onPasswordChanged,
                              enabled: !_submitting,
                            ),
                            if (_passwordStrength > 0) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _PasswordStrengthMeter(score: _passwordStrength),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            AuthTextField(
                              controller: _confirmPasswordController,
                              label: AppStrings.confirmPasswordLabel,
                              hint: AppStrings.confirmPasswordHint,
                              prefixIcon: Icons.verified_user_outlined,
                              isPassword: true,
                              textInputAction: TextInputAction.done,
                              autofillHints: const [AutofillHints.newPassword],
                              validator: (value) =>
                                  Validators.validateConfirmPassword(
                                value,
                                _passwordController.text,
                              ),
                              enabled: !_submitting,
                              onFieldSubmitted: (_) => _submit(),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            if (_errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: colors.errorContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onErrorContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                            ],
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
                                  : const Text(AppStrings.createAccountCta),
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
                        AppStrings.haveAccountPrompt,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      TextButton(
                        onPressed: _submitting ? null : widget.onOpenLogin,
                        child: const Text(AppStrings.signInCta),
                      ),
                    ],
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

class _PasswordStrengthMeter extends StatelessWidget {
  const _PasswordStrengthMeter({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final (label, color) = switch (score) {
      1 => ('Weak password', AppColors.negativeFor(brightness)),
      2 => ('Fair password', AppColors.accent),
      _ => ('Strong password', AppColors.positiveFor(brightness)),
    };

    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(3, (index) {
              final filled = index < score;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  height: 4,
                  margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: filled
                        ? color
                        : Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import 'auth_text_field.dart';

/// Bottom sheet allowing the user to update their account password with
/// current-password verification, strength indicator, and confirmation match.
class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({
    super.key,
    required this.onVerifyCurrentPassword,
    required this.onChangePassword,
  });

  final bool Function(String currentPassword) onVerifyCurrentPassword;
  final Future<void> Function(String newPassword) onChangePassword;

  static Future<bool?> show(
    BuildContext context, {
    required bool Function(String currentPassword) onVerifyCurrentPassword,
    required Future<void> Function(String newPassword) onChangePassword,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => ChangePasswordSheet(
        onVerifyCurrentPassword: onVerifyCurrentPassword,
        onChangePassword: onChangePassword,
      ),
    );
  }

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _submitting = false;
  String? _currentPasswordError;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _currentPasswordError = null);
    if (!_formKey.currentState!.validate()) return;

    final current = _currentController.text;
    if (!widget.onVerifyCurrentPassword(current)) {
      setState(
        () => _currentPasswordError = 'Current password is incorrect',
      );
      return;
    }

    setState(() => _submitting = true);
    await widget.onChangePassword(_newController.text);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final strength = Validators.passwordStrength(_newController.text);

    final (strengthLabel, strengthColor) = switch (strength) {
      0 => ('', colors.outlineVariant),
      1 => ('Weak password', AppColors.negativeFor(theme.brightness)),
      2 => ('Good password', AppColors.accent),
      _ => ('Strong password', AppColors.positiveFor(theme.brightness)),
    };

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  0,
                  AppSpacing.xl,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.changePassword,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      AppStrings.changePasswordSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AuthTextField(
                      controller: _currentController,
                      label: AppStrings.currentPasswordLabel,
                      hint: AppStrings.currentPasswordHint,
                      prefixIcon: Icons.lock_outline_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validateLoginPassword,
                      onChanged: (_) {
                        if (_currentPasswordError != null) {
                          setState(() => _currentPasswordError = null);
                        }
                      },
                    ),
                    if (_currentPasswordError != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Padding(
                        padding: const EdgeInsets.only(left: AppSpacing.sm),
                        child: Text(
                          _currentPasswordError!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      controller: _newController,
                      label: AppStrings.newPasswordLabel,
                      hint: AppStrings.newPasswordHint,
                      prefixIcon: Icons.lock_reset_rounded,
                      isPassword: true,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validatePassword,
                      onChanged: (_) => setState(() {}),
                    ),
                    if (strength > 0) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          for (var i = 1; i <= 3; i++) ...[
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                height: 4,
                                decoration: BoxDecoration(
                                  color: i <= strength
                                      ? strengthColor
                                      : colors.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            if (i < 3) const SizedBox(width: AppSpacing.xs),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        strengthLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: strengthColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      controller: _confirmController,
                      label: AppStrings.confirmNewPasswordLabel,
                      hint: AppStrings.confirmNewPasswordHint,
                      prefixIcon: Icons.verified_user_outlined,
                      isPassword: true,
                      textInputAction: TextInputAction.done,
                      validator: (value) => Validators.validateConfirmPassword(
                        value,
                        _newController.text,
                      ),
                      onFieldSubmitted: (_) => _submit(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppStrings.localAuthNote,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: const Icon(Icons.check_rounded),
                label: const Text(AppStrings.updatePasswordCta),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

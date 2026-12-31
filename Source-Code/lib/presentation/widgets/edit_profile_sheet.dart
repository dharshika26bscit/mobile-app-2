import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/validators.dart';
import '../../domain/entities/user_profile.dart';
import 'auth_text_field.dart';
import 'profile_avatar.dart';
import 'profile_photo_sheet.dart';

/// Bottom sheet for editing the user's name, email, phone number, and photo.
class EditProfileSheet extends StatefulWidget {
  const EditProfileSheet({
    super.key,
    required this.profile,
  });

  final UserProfile profile;

  static Future<UserProfile?> show(
    BuildContext context, {
    required UserProfile profile,
  }) {
    return showModalBottomSheet<UserProfile>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => EditProfileSheet(profile: profile),
    );
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late UserProfile _draft = widget.profile;
  late final TextEditingController _nameController =
      TextEditingController(text: widget.profile.name);
  late final TextEditingController _emailController =
      TextEditingController(text: widget.profile.email);
  late final TextEditingController _phoneController =
      TextEditingController(text: widget.profile.phoneNumber);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _openPhotoPicker() async {
    final updated = await ProfilePhotoSheet.show(
      context,
      profile: _draft.copyWith(name: _nameController.text.trim()),
    );
    if (updated == null || !mounted) return;
    setState(() {
      _draft = _draft.copyWith(
        avatarStyle: updated.avatarStyle,
        photoUrl: updated.photoUrl,
        clearPhotoUrl: !updated.hasPhotoUrl,
      );
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = _draft.copyWith(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
    );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                      AppStrings.editProfile,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      AppStrings.editProfileSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Center(
                      child: ProfileAvatar(
                        profile: _draft.copyWith(
                          name: _nameController.text.trim().isEmpty
                              ? _draft.name
                              : _nameController.text.trim(),
                        ),
                        size: 76,
                        borderColor: colors.outlineVariant,
                        onEditTap: _openPhotoPicker,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AuthTextField(
                      controller: _nameController,
                      label: AppStrings.fullNameLabel,
                      hint: AppStrings.fullNameHint,
                      prefixIcon: Icons.person_outline_rounded,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validateName,
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      controller: _emailController,
                      label: AppStrings.emailLabel,
                      hint: AppStrings.emailHint,
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: Validators.validateEmail,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AuthTextField(
                      controller: _phoneController,
                      label: AppStrings.phoneNumberLabel,
                      hint: AppStrings.phoneNumberHint,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      validator: Validators.validatePhone,
                      onFieldSubmitted: (_) => _save(),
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
                onPressed: _save,
                icon: const Icon(Icons.save_outlined),
                label: const Text(AppStrings.saveChangesCta),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

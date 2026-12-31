import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../domain/entities/user_profile.dart';
import 'profile_avatar.dart';

/// Bottom sheet allowing the user to pick an avatar gradient preset or set an
/// optional photo URL with live preview.
class ProfilePhotoSheet extends StatefulWidget {
  const ProfilePhotoSheet({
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
      builder: (_) => ProfilePhotoSheet(profile: profile),
    );
  }

  @override
  State<ProfilePhotoSheet> createState() => _ProfilePhotoSheetState();
}

class _ProfilePhotoSheetState extends State<ProfilePhotoSheet> {
  final _formKey = GlobalKey<FormState>();
  late AvatarStyle _selectedStyle = widget.profile.avatarStyle;
  late final TextEditingController _urlController =
      TextEditingController(text: widget.profile.photoUrl ?? '');

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  UserProfile get _previewProfile => widget.profile.copyWith(
        avatarStyle: _selectedStyle,
        photoUrl: _urlController.text.trim(),
        clearPhotoUrl: _urlController.text.trim().isEmpty,
      );

  String? _validateUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!trimmed.startsWith('https://') && !trimmed.startsWith('http://')) {
      return 'URL must start with https:// or http://';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAuthority) {
      return 'Enter a valid image URL';
    }
    return null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_previewProfile);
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
                      AppStrings.profilePhotoTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      AppStrings.profilePhotoSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Center(
                      child: ProfileAvatar(
                        profile: _previewProfile,
                        size: 92,
                        borderColor: colors.outlineVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      AppStrings.avatarStyleLabel,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        for (final style in AvatarStyle.values)
                          ChoiceChip(
                            label: Text(style.label),
                            avatar: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: avatarGradientFor(style),
                                ),
                              ),
                            ),
                            selected: _selectedStyle == style,
                            onSelected: (_) =>
                                setState(() => _selectedStyle = style),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    TextFormField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      validator: _validateUrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: AppStrings.photoUrlLabel,
                        hintText: AppStrings.photoUrlHint,
                        prefixIcon: Icon(
                          Icons.link_rounded,
                          color: colors.onSurfaceVariant,
                        ),
                        suffixIcon: _urlController.text.isNotEmpty
                            ? IconButton(
                                tooltip: AppStrings.removePhotoCta,
                                onPressed: () {
                                  _urlController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.close_rounded),
                              )
                            : null,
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
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: const Text(AppStrings.savePhotoCta),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import 'app_button.dart';

/// Interactive rounded bottom sheet previewing Splitra's quick expense flow.
class QuickAddExpenseSheet extends StatefulWidget {
  const QuickAddExpenseSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const QuickAddExpenseSheet(),
    );
  }

  @override
  State<QuickAddExpenseSheet> createState() => _QuickAddExpenseSheetState();
}

class _QuickAddExpenseSheetState extends State<QuickAddExpenseSheet> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _splitMethod = AppStrings.splitEqually;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onSave() {
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text(AppStrings.comingSoonMessage)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xxl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.primarySeed.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primarySeed,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.quickAddTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        AppStrings.quickAddSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            TextField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: AppStrings.expenseTitleLabel,
                hintText: AppStrings.expenseTitleHint,
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: AppStrings.expenseAmountLabel,
                hintText: AppStrings.expenseAmountHint,
                prefixIcon: Icon(Icons.currency_rupee_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppStrings.splitTypeLabel,
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: AppStrings.splitEqually,
                    icon: Icon(Icons.balance_rounded, size: 18),
                    label: Text(AppStrings.splitEqually),
                  ),
                  ButtonSegment(
                    value: AppStrings.splitExact,
                    icon: Icon(Icons.pin_rounded, size: 18),
                    label: Text(AppStrings.splitExact),
                  ),
                  ButtonSegment(
                    value: AppStrings.splitPercent,
                    icon: Icon(Icons.percent_rounded, size: 18),
                    label: Text(AppStrings.splitPercent),
                  ),
                ],
                selected: {_splitMethod},
                onSelectionChanged: (selection) {
                  setState(() => _splitMethod = selection.first);
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: AppStrings.savePreviewCta,
              icon: Icons.check_rounded,
              expand: true,
              onPressed: _onSave,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/payment_record.dart';
import 'category_icon_badge.dart';

/// Modal bottom sheet requiring explicit user confirmation before updating
/// a member's payment status to Paid or reverting it to Not paid.
class PaymentConfirmationSheet extends StatefulWidget {
  const PaymentConfirmationSheet({
    super.key,
    required this.record,
    required this.markAsPaid,
  });

  final PaymentRecord record;
  final bool markAsPaid;

  static Future<PaymentRecord?> show(
    BuildContext context, {
    required PaymentRecord record,
    required bool markAsPaid,
  }) {
    return showModalBottomSheet<PaymentRecord>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PaymentConfirmationSheet(
        record: record,
        markAsPaid: markAsPaid,
      ),
    );
  }

  @override
  State<PaymentConfirmationSheet> createState() =>
      _PaymentConfirmationSheetState();
}

class _PaymentConfirmationSheetState extends State<PaymentConfirmationSheet> {
  static const _methods = ['UPI', 'Cash', 'Card', 'Bank transfer'];

  late String _selectedMethod = widget.record.paymentMethod ?? 'UPI';
  late final TextEditingController _noteController = TextEditingController(
    text: widget.record.note,
  );

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _confirm() {
    final record = widget.record;
    final updated = widget.markAsPaid
        ? record.copyWith(
            status: PaymentStatus.paid,
            amountPaid: record.amountDue,
            paidAt: DateTime.now(),
            paymentMethod: _selectedMethod,
            note: _noteController.text.trim(),
          )
        : record.copyWith(
            status: PaymentStatus.unpaid,
            amountPaid: 0.0,
            clearPaidAt: true,
            note: _noteController.text.trim(),
          );
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final brightness = theme.brightness;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final record = widget.record;
    final markAsPaid = widget.markAsPaid;
    final accentColor = markAsPaid
        ? AppColors.positiveFor(brightness)
        : AppColors.negativeFor(brightness);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.xl + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CategoryIconBadge(
                  icon: markAsPaid
                      ? Icons.verified_rounded
                      : Icons.restore_rounded,
                  color: accentColor,
                  size: 46,
                  iconSize: 24,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        markAsPaid
                            ? AppStrings.confirmPaymentTitle
                            : AppStrings.revertPaymentTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        markAsPaid
                            ? AppStrings.confirmPaymentSubtitle
                            : AppStrings.revertPaymentSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.memberName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          record.groupName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        markAsPaid ? 'Amount to confirm' : 'Balance restored',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(
                          markAsPaid
                              ? record.remainingBalance
                              : record.amountDue,
                        ),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: accentColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (markAsPaid) ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                AppStrings.paymentModeLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: _methods.map((method) {
                  return ChoiceChip(
                    selected: _selectedMethod == method,
                    label: Text(method),
                    onSelected: (_) =>
                        setState(() => _selectedMethod = method),
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _noteController,
              maxLines: 2,
              minLines: 1,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                hintText: 'Reference ID or confirmation note',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _confirm,
                    style: FilledButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.white,
                    ),
                    icon: Icon(
                      markAsPaid ? Icons.check_rounded : Icons.restore_rounded,
                      size: 18,
                    ),
                    label: Text(
                      markAsPaid
                          ? AppStrings.confirmPaymentCta
                          : AppStrings.revertPaymentCta,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

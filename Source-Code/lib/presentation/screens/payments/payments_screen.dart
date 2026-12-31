import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/payment_record.dart';
import '../../../domain/usecases/build_payment_summary.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/payment_confirmation_sheet.dart';
import '../../widgets/payment_member_tile.dart';
import '../../widgets/section_header.dart';
import '../../widgets/summary_stat_card.dart';

enum _PaymentFilter { all, unpaid, paid }

/// Full Payment Tracking screen displaying who has paid, who has not paid,
/// total contributions, remaining balances, and confirmation-gated updates.
class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({
    super.key,
    required this.records,
    required this.onUpdateRecord,
  });

  final List<PaymentRecord> records;
  final Future<void> Function(PaymentRecord updated) onUpdateRecord;

  static Future<void> open(
    BuildContext context, {
    required List<PaymentRecord> records,
    required Future<void> Function(PaymentRecord updated) onUpdateRecord,
  }) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => PaymentsScreen(
          records: records,
          onUpdateRecord: onUpdateRecord,
        ),
      ),
    );
  }

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final _summaryBuilder = const BuildPaymentSummary();
  late List<PaymentRecord> _records = widget.records;
  _PaymentFilter _filter = _PaymentFilter.all;
  String? _selectedGroup;

  List<String> get _groups {
    final names = _records.map((r) => r.groupName).toSet().toList()..sort();
    return names;
  }

  List<PaymentRecord> get _groupFiltered {
    if (_selectedGroup == null) return _records;
    return _records.where((r) => r.groupName == _selectedGroup).toList();
  }

  Future<void> _confirmToggle(PaymentRecord record) async {
    final confirmed = await PaymentConfirmationSheet.show(
      context,
      record: record,
      markAsPaid: !record.isPaid,
    );
    if (confirmed == null || !mounted) return;

    setState(() {
      _records = _records
          .map((item) => item.id == confirmed.id ? confirmed : item)
          .toList();
    });
    await widget.onUpdateRecord(confirmed);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            confirmed.isPaid
                ? '${confirmed.memberName} — ${AppStrings.paymentConfirmedMessage}'
                : '${confirmed.memberName} — ${AppStrings.paymentRevertedMessage}',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final paddingH = Responsive.horizontalPadding(context);

    final scoped = _groupFiltered;
    final summary = _summaryBuilder(scoped);

    final visiblePaid =
        _filter == _PaymentFilter.unpaid ? <PaymentRecord>[] : summary.paidMembers;
    final visibleUnpaid =
        _filter == _PaymentFilter.paid ? <PaymentRecord>[] : summary.unpaidMembers;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.paymentsTitle),
      ),
      body: ResponsiveContainer(
        maxWidth: 680,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            paddingH,
            AppSpacing.sm,
            paddingH,
            AppSpacing.xxxl,
          ),
          children: [
            // Signature progress hero card showing contributions vs remaining balance.
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryDeep,
                      AppColors.primarySeed,
                      AppColors.secondary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.totalContributionsLabel.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white70,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        CurrencyFormatter.format(summary.totalContributions),
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: summary.completionFraction,
                        minHeight: 8,
                        color: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.24),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.xs,
                      children: [
                        Text(
                          '${AppStrings.remainingBalanceLabel}: ${CurrencyFormatter.format(summary.remainingBalance)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${summary.paidCount} of ${summary.totalCount} paid',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Tappable Paid vs Not paid count KPI cards.
            Row(
              children: [
                Expanded(
                  child: SummaryStatCard(
                    label: AppStrings.paidMembersTitle,
                    value: '${summary.paidCount}',
                    subtitle: 'Settled',
                    icon: Icons.check_circle_rounded,
                    accentColor: AppColors.positiveFor(brightness),
                    onTap: () =>
                        setState(() => _filter = _PaymentFilter.paid),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SummaryStatCard(
                    label: AppStrings.unpaidMembersTitle,
                    value: '${summary.unpaidCount}',
                    subtitle:
                        CurrencyFormatter.format(summary.remainingBalance),
                    icon: Icons.hourglass_bottom_rounded,
                    accentColor: AppColors.negativeFor(brightness),
                    onTap: () =>
                        setState(() => _filter = _PaymentFilter.unpaid),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Status filter chips.
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  selected: _filter == _PaymentFilter.all,
                  label: const Text('All'),
                  onSelected: (_) =>
                      setState(() => _filter = _PaymentFilter.all),
                ),
                ChoiceChip(
                  selected: _filter == _PaymentFilter.unpaid,
                  label: Text('Not paid (${summary.unpaidCount})'),
                  onSelected: (_) =>
                      setState(() => _filter = _PaymentFilter.unpaid),
                ),
                ChoiceChip(
                  selected: _filter == _PaymentFilter.paid,
                  label: Text('Paid (${summary.paidCount})'),
                  onSelected: (_) =>
                      setState(() => _filter = _PaymentFilter.paid),
                ),
              ],
            ),

            // Group filter bar when multiple groups exist.
            if (_groups.length > 1) ...[
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    FilterChip(
                      selected: _selectedGroup == null,
                      label: const Text('All groups'),
                      onSelected: (_) => setState(() => _selectedGroup = null),
                    ),
                    for (final groupName in _groups) ...[
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        selected: _selectedGroup == groupName,
                        label: Text(groupName),
                        onSelected: (_) =>
                            setState(() => _selectedGroup = groupName),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),

            if (visibleUnpaid.isEmpty && visiblePaid.isEmpty)
              EmptyStateView(
                icon: Icons.account_balance_wallet_outlined,
                title: AppStrings.noPaymentsTitle,
                message: AppStrings.noPaymentsMessage,
                actionLabel: AppStrings.clearFilter,
                onAction: () => setState(() {
                  _filter = _PaymentFilter.all;
                  _selectedGroup = null;
                }),
              )
            else ...[
              if (visibleUnpaid.isNotEmpty) ...[
                SectionHeader(
                  title:
                      '${AppStrings.unpaidMembersTitle} (${visibleUnpaid.length})',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < visibleUnpaid.length; i++) ...[
                  PaymentMemberTile(
                    record: visibleUnpaid[i],
                    onTogglePaid: () => _confirmToggle(visibleUnpaid[i]),
                  ),
                  if (i < visibleUnpaid.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
              if (visiblePaid.isNotEmpty) ...[
                SectionHeader(
                  title:
                      '${AppStrings.paidMembersTitle} (${visiblePaid.length})',
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < visiblePaid.length; i++) ...[
                  PaymentMemberTile(
                    record: visiblePaid[i],
                    onTogglePaid: () => _confirmToggle(visiblePaid[i]),
                  ),
                  if (i < visiblePaid.length - 1)
                    const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ],
          ],
        ),
      ),
    );
  }
}

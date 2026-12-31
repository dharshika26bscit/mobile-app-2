import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/errors/failures.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/expense_group.dart';
import '../../domain/entities/expense_request.dart';
import '../../domain/usecases/create_expense_request.dart';
import '../utils/expense_style.dart';
import 'category_icon_badge.dart';

/// Modal bottom sheet allowing users to send shared expense requests to
/// one or multiple group members with amount, reason, and due date.
class SendRequestSheet extends StatefulWidget {
  const SendRequestSheet({
    super.key,
    required this.groups,
    required this.existingRequests,
    this.senderName,
  });

  final List<ExpenseGroup> groups;
  final List<ExpenseRequest> existingRequests;
  final String? senderName;

  static Future<List<ExpenseRequest>?> show(
    BuildContext context, {
    required List<ExpenseGroup> groups,
    required List<ExpenseRequest> existingRequests,
    String? senderName,
  }) {
    return showModalBottomSheet<List<ExpenseRequest>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SendRequestSheet(
        groups: groups,
        existingRequests: existingRequests,
        senderName: senderName,
      ),
    );
  }

  @override
  State<SendRequestSheet> createState() => _SendRequestSheetState();
}

class _SendRequestSheetState extends State<SendRequestSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _reasonController = TextEditingController();
  final _customRecipientController = TextEditingController();
  final _createUseCase = const CreateExpenseRequest();

  String? _selectedGroupId;
  final Set<String> _selectedRecipients = {};
  final List<String> _customRecipients = [];
  bool _splitEqually = false;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 3));
  String? _errorText;

  @override
  void initState() {
    super.initState();
    if (widget.groups.isNotEmpty) {
      _selectedGroupId = widget.groups.first.id;
      _prefillGroupRecipients();
    }
    _amountController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    _customRecipientController.dispose();
    super.dispose();
  }

  ExpenseGroup? get _selectedGroup {
    if (_selectedGroupId == null) return null;
    for (final group in widget.groups) {
      if (group.id == _selectedGroupId) return group;
    }
    return null;
  }

  List<String> get _memberChoices {
    final group = _selectedGroup;
    final names = <String>{
      if (group != null)
        ...group.members.where((m) => m.trim().toLowerCase() != 'you'),
      ..._customRecipients,
    };
    return names.toList();
  }

  void _prefillGroupRecipients() {
    final choices = _memberChoices;
    _selectedRecipients.clear();
    if (choices.isNotEmpty) {
      _selectedRecipients.add(choices.first);
    }
  }

  void _addCustomRecipient() {
    final name = _customRecipientController.text.trim();
    if (name.length < 2) return;
    setState(() {
      if (!_customRecipients
          .any((r) => r.toLowerCase() == name.toLowerCase())) {
        _customRecipients.add(name);
      }
      _selectedRecipients.add(name);
      _customRecipientController.clear();
      _errorText = null;
    });
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  double get _parsedAmount =>
      double.tryParse(_amountController.text.trim().replaceAll(',', '')) ?? 0.0;

  void _submit() {
    if (_customRecipientController.text.trim().length >= 2) {
      _addCustomRecipient();
    }
    setState(() => _errorText = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedRecipients.isEmpty) {
      setState(() => _errorText = 'Select at least one group member.');
      return;
    }

    final group = _selectedGroup;
    try {
      final created = _createUseCase(
        recipients: _selectedRecipients.toList(),
        amount: _parsedAmount,
        reason: _reasonController.text,
        dueDate: _dueDate,
        senderName: widget.senderName ?? 'You',
        existingRequests: widget.existingRequests,
        groupId: group?.id,
        groupName: group?.name,
        splitEqually: _splitEqually,
      );
      Navigator.of(context).pop(created);
    } on ValidationFailure catch (failure) {
      setState(() => _errorText = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final recipientCount = _selectedRecipients.length;
    final amount = _parsedAmount;
    final totalPreview = amount <= 0 || recipientCount == 0
        ? null
        : _splitEqually
            ? '${CurrencyFormatter.format(amount / recipientCount)} each across $recipientCount ${recipientCount == 1 ? 'member' : 'members'}'
            : '${CurrencyFormatter.format(amount * recipientCount)} total from $recipientCount ${recipientCount == 1 ? 'member' : 'members'}';

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.9,
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xl + bottomInset,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const CategoryIconBadge(
                    icon: Icons.send_rounded,
                    color: AppColors.primarySeed,
                    size: 44,
                    iconSize: 22,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.sendRequestTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          AppStrings.sendRequestSubtitle,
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
              if (widget.groups.isNotEmpty) ...[
                DropdownButtonFormField<String?>(
                  initialValue: _selectedGroupId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: AppStrings.expenseGroupLabel,
                    prefixIcon: Icon(Icons.groups_outlined),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('General (No group)'),
                    ),
                    for (final group in widget.groups)
                      DropdownMenuItem<String?>(
                        value: group.id,
                        child: Text(
                          group.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() {
                    _selectedGroupId = value;
                    _prefillGroupRecipients();
                  }),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Text(
                AppStrings.requestRecipientLabel,
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              if (_memberChoices.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _memberChoices.map((member) {
                    final selected = _selectedRecipients.contains(member);
                    return FilterChip(
                      selected: selected,
                      label: Text(member),
                      onSelected: (enabled) => setState(() {
                        if (enabled) {
                          _selectedRecipients.add(member);
                        } else {
                          _selectedRecipients.remove(member);
                        }
                        _errorText = null;
                      }),
                    );
                  }).toList(),
                ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _customRecipientController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addCustomRecipient(),
                      decoration: const InputDecoration(
                        hintText: 'Add another member name',
                        prefixIcon: Icon(Icons.person_add_alt_1_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    height: 50,
                    child: FilledButton.tonal(
                      onPressed: _addCustomRecipient,
                      child: const Text(AppStrings.addMemberCta),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: _splitEqually
                      ? AppStrings.requestTotalAmountLabel
                      : AppStrings.requestAmountLabel,
                  hintText: AppStrings.expenseAmountHint,
                  prefixText: '${AppConstants.defaultCurrencySymbol} ',
                  prefixIcon: const Icon(Icons.currency_rupee_rounded),
                ),
                validator: (value) {
                  final cleaned = value?.trim().replaceAll(',', '') ?? '';
                  if (cleaned.isEmpty) return 'Please enter an amount';
                  final parsed = double.tryParse(cleaned);
                  if (parsed == null || parsed <= 0) {
                    return 'Enter an amount greater than 0';
                  }
                  return null;
                },
              ),
              if (recipientCount > 1)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(AppStrings.splitAcrossSelected),
                  subtitle: Text(
                    'Divide entered amount across $recipientCount members',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  value: _splitEqually,
                  onChanged: (value) => setState(() => _splitEqually = value),
                ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _reasonController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: AppStrings.requestReasonLabel,
                  hintText: AppStrings.requestReasonHint,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.length < 2) {
                    return 'Please enter a reason for this request';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              InkWell(
                onTap: _pickDueDate,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: AppStrings.requestDueDateLabel,
                    prefixIcon: Icon(Icons.event_rounded),
                    suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                  ),
                  child: Text(
                    ExpenseStyle.formatDate(_dueDate),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
              if (totalPreview != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          totalPreview,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (_errorText != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _errorText!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.send_rounded),
                label: const Text(AppStrings.sendRequestCta),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

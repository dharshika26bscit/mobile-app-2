import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_entry.dart';
import '../../../domain/entities/expense_group.dart';
import '../../../domain/usecases/create_expense_entry.dart';
import '../../utils/expense_style.dart';
import '../../widgets/app_card.dart';
import '../../widgets/category_icon_badge.dart';

/// Full-screen form allowing users to enter expense title, amount, category,
/// date, description, and payer details, then save to the expense list.
class ExpenseEntryScreen extends StatefulWidget {
  const ExpenseEntryScreen({
    super.key,
    required this.groups,
    required this.existingExpenses,
    this.defaultPayerName,
  });

  final List<ExpenseGroup> groups;
  final List<ExpenseEntry> existingExpenses;
  final String? defaultPayerName;

  /// Pushes [ExpenseEntryScreen] and returns the newly saved [ExpenseEntry].
  static Future<ExpenseEntry?> open(
    BuildContext context, {
    required List<ExpenseGroup> groups,
    required List<ExpenseEntry> existingExpenses,
    String? defaultPayerName,
  }) {
    return Navigator.of(context).push<ExpenseEntry>(
      MaterialPageRoute(
        builder: (_) => ExpenseEntryScreen(
          groups: groups,
          existingExpenses: existingExpenses,
          defaultPayerName: defaultPayerName,
        ),
      ),
    );
  }

  @override
  State<ExpenseEntryScreen> createState() => _ExpenseEntryScreenState();
}

class _ExpenseEntryScreenState extends State<ExpenseEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final TextEditingController _payerController = TextEditingController(
    text: (widget.defaultPayerName != null &&
            widget.defaultPayerName!.trim().isNotEmpty)
        ? widget.defaultPayerName!.trim()
        : 'You',
  );
  final _createExpenseUseCase = const CreateExpenseEntry();

  ExpenseCategory _selectedCategory = ExpenseCategory.food;
  PaymentMode _selectedPaymentMode = PaymentMode.upi;
  DateTime _selectedDate = DateTime.now();
  String? _selectedGroupId;
  String? _formError;

  @override
  void initState() {
    super.initState();
    if (widget.groups.isNotEmpty) {
      _selectedGroupId = widget.groups.first.id;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _payerController.dispose();
    super.dispose();
  }

  ExpenseGroup? get _selectedGroup {
    if (_selectedGroupId == null) return null;
    for (final group in widget.groups) {
      if (group.id == _selectedGroupId) return group;
    }
    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _saveExpense() {
    setState(() => _formError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final parsedAmount = double.tryParse(
      _amountController.text.trim().replaceAll(',', ''),
    );
    if (parsedAmount == null || parsedAmount <= 0) {
      setState(() => _formError = 'Enter a valid amount greater than 0.');
      return;
    }

    final group = _selectedGroup;

    try {
      final entry = _createExpenseUseCase(
        title: _titleController.text,
        amount: parsedAmount,
        category: _selectedCategory,
        date: _selectedDate,
        description: _descriptionController.text,
        payerName: _payerController.text,
        paymentMode: _selectedPaymentMode,
        existingExpenses: widget.existingExpenses,
        groupId: group?.id,
        groupName: group?.name,
      );
      Navigator.of(context).pop(entry);
    } on ValidationFailure catch (failure) {
      setState(() => _formError = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final paddingH = Responsive.horizontalPadding(context);
    final selectedGroup = _selectedGroup;
    final categoryColor = ExpenseStyle.categoryColor(_selectedCategory);

    final payerSuggestions = <String>{
      'You',
      if (widget.defaultPayerName != null &&
          widget.defaultPayerName!.trim().isNotEmpty)
        widget.defaultPayerName!.trim(),
      if (selectedGroup != null) ...selectedGroup.members,
    }.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.quickAddTitle),
      ),
      body: ResponsiveContainer(
        maxWidth: 600,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              paddingH,
              AppSpacing.sm,
              paddingH,
              AppSpacing.xxxl,
            ),
            children: [
              // Highlighted title + amount card.
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        CategoryIconBadge(
                          icon: ExpenseStyle.categoryIcon(_selectedCategory),
                          color: categoryColor,
                          size: 46,
                          iconSize: 22,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ExpenseStyle.categoryLabel(_selectedCategory),
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: categoryColor,
                                ),
                              ),
                              Text(
                                AppStrings.quickAddSubtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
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
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: AppStrings.expenseTitleLabel,
                        hintText: AppStrings.expenseTitleHint,
                        prefixIcon: Icon(Icons.edit_note_rounded),
                      ),
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.isEmpty) {
                          return 'Please enter an expense title';
                        }
                        if (trimmed.length < 2) {
                          return 'Title must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: AppStrings.expenseAmountLabel,
                        hintText: AppStrings.expenseAmountHint,
                        prefixText: '${AppConstants.defaultCurrencySymbol} ',
                        prefixIcon: Icon(Icons.currency_rupee_rounded),
                      ),
                      validator: (value) {
                        final cleaned =
                            value?.trim().replaceAll(',', '') ?? '';
                        if (cleaned.isEmpty) return 'Please enter an amount';
                        final amount = double.tryParse(cleaned);
                        if (amount == null || amount <= 0) {
                          return 'Enter an amount greater than 0';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Category selector card.
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.expenseCategoryLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: ExpenseCategory.values.map((category) {
                        final selected = category == _selectedCategory;
                        final tint = ExpenseStyle.categoryColor(category);
                        return ChoiceChip(
                          selected: selected,
                          avatar: Icon(
                            ExpenseStyle.categoryIcon(category),
                            size: 16,
                            color: selected ? colors.onPrimaryContainer : tint,
                          ),
                          label: Text(ExpenseStyle.categoryLabel(category)),
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Date and description card.
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: AppStrings.expenseDateLabel,
                          prefixIcon: Icon(Icons.calendar_today_rounded),
                          suffixIcon: Icon(Icons.arrow_drop_down_rounded),
                        ),
                        child: Text(
                          ExpenseStyle.formatDate(_selectedDate),
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      minLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: AppStrings.expenseDescriptionLabel,
                        hintText: AppStrings.expenseDescriptionHint,
                        prefixIcon: Icon(Icons.notes_rounded),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Payer details card.
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      AppStrings.payerDetailsLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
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
                        onChanged: (value) =>
                            setState(() => _selectedGroupId = value),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    TextFormField(
                      controller: _payerController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: AppStrings.paidByLabel,
                        hintText: AppStrings.paidByHint,
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) {
                        final trimmed = value?.trim() ?? '';
                        if (trimmed.length < 2) {
                          return 'Please enter who paid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: payerSuggestions.take(6).map((name) {
                        final isSelected =
                            _payerController.text.trim().toLowerCase() ==
                                name.toLowerCase();
                        return ChoiceChip(
                          selected: isSelected,
                          label: Text(name),
                          onSelected: (_) => setState(() {
                            _payerController.text = name;
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      AppStrings.paymentModeLabel,
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: PaymentMode.values.map((mode) {
                        final selected = mode == _selectedPaymentMode;
                        return ChoiceChip(
                          selected: selected,
                          avatar: Icon(
                            ExpenseStyle.paymentModeIcon(mode),
                            size: 16,
                          ),
                          label: Text(ExpenseStyle.paymentModeLabel(mode)),
                          onSelected: (_) =>
                              setState(() => _selectedPaymentMode = mode),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              if (_formError != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  _formError!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: _saveExpense,
                icon: const Icon(Icons.check_rounded),
                label: const Text(AppStrings.saveExpenseCta),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

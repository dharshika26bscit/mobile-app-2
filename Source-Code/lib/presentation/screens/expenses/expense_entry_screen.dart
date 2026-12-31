import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/errors/failures.dart';
import '../../../core/utils/responsive.dart';
import '../../../domain/entities/expense_entry.dart';
import '../../../domain/entities/expense_group.dart';
import '../../../domain/entities/expense_split.dart';
import '../../../domain/usecases/calculate_expense_split.dart';
import '../../../domain/usecases/create_expense_entry.dart';
import '../../utils/expense_style.dart';
import '../../widgets/app_card.dart';
import '../../widgets/category_icon_badge.dart';
import '../../widgets/expense_split_section.dart';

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
  final _splitCalculator = const CalculateExpenseSplit();

  ExpenseCategory _selectedCategory = ExpenseCategory.food;
  PaymentMode _selectedPaymentMode = PaymentMode.upi;
  SplitMethod _splitMethod = SplitMethod.equal;
  DateTime _selectedDate = DateTime.now();
  String? _selectedGroupId;
  String? _formError;

  final Set<String> _includedMembers = {};
  final Map<String, TextEditingController> _customControllers = {};
  final Map<String, TextEditingController> _percentControllers = {};

  @override
  void initState() {
    super.initState();
    if (widget.groups.isNotEmpty) {
      _selectedGroupId = widget.groups.first.id;
    }
    _syncSplitMembers(resetValues: true);
    _amountController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    _payerController.dispose();
    for (final controller in _customControllers.values) {
      controller.dispose();
    }
    for (final controller in _percentControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<String> get _availableSplitMembers {
    final group = _selectedGroup;
    if (group != null && group.members.isNotEmpty) {
      return group.members;
    }
    final payer = _payerController.text.trim();
    return [payer.isNotEmpty ? payer : 'You'];
  }

  double get _parsedAmount =>
      double.tryParse(_amountController.text.trim().replaceAll(',', '')) ?? 0.0;

  void _syncSplitMembers({bool resetValues = false}) {
    final members = _availableSplitMembers;
    for (final member in members) {
      _customControllers.putIfAbsent(member, TextEditingController.new);
      _percentControllers.putIfAbsent(member, TextEditingController.new);
    }
    if (resetValues || _includedMembers.isEmpty) {
      _includedMembers
        ..clear()
        ..addAll(members);
      _autoBalanceValues();
    } else {
      _includedMembers.removeWhere((m) => !members.contains(m));
      if (_includedMembers.isEmpty) {
        _includedMembers.addAll(members);
      }
    }
  }

  void _autoBalanceValues() {
    final activeMembers = _availableSplitMembers
        .where((m) => _includedMembers.contains(m))
        .toList();
    if (activeMembers.isEmpty) return;

    final equalAmounts = _splitCalculator.calculate(
      totalAmount: _parsedAmount,
      members: activeMembers,
      method: SplitMethod.equal,
    );
    for (final share in equalAmounts.shares) {
      _customControllers[share.memberName]?.text =
          _parsedAmount > 0 ? share.amount.toStringAsFixed(2) : '';
    }

    final count = activeMembers.length;
    final baseTenths = 1000 ~/ count;
    final remainder = 1000 % count;
    for (var i = 0; i < count; i++) {
      final tenths = baseTenths + (i < remainder ? 1 : 0);
      _percentControllers[activeMembers[i]]?.text =
          (tenths / 10.0).toStringAsFixed(1);
    }
  }

  SplitCalculationResult _computeSplit() {
    final activeMembers = _availableSplitMembers
        .where((m) => _includedMembers.contains(m))
        .toList();
    final customMap = <String, double>{
      for (final member in activeMembers)
        member: double.tryParse(
              _customControllers[member]?.text.trim().replaceAll(',', '') ?? '',
            ) ??
            0.0,
    };
    final percentMap = <String, double>{
      for (final member in activeMembers)
        member: double.tryParse(
              _percentControllers[member]?.text.trim() ?? '',
            ) ??
            0.0,
    };
    return _splitCalculator.calculate(
      totalAmount: _parsedAmount,
      members: activeMembers,
      method: _splitMethod,
      customAmounts: customMap,
      percentages: percentMap,
    );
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

    final parsedAmount = _parsedAmount;
    if (parsedAmount <= 0) {
      setState(() => _formError = 'Enter a valid amount greater than 0.');
      return;
    }

    final splitResult = _computeSplit();
    if (!splitResult.isValid) {
      setState(
        () => _formError =
            splitResult.errorMessage ?? 'Please balance the expense split.',
      );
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
        splitMethod: _splitMethod,
        shares: splitResult.shares,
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
                        onChanged: (value) => setState(() {
                          _selectedGroupId = value;
                          _syncSplitMembers(resetValues: true);
                        }),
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

              const SizedBox(height: AppSpacing.lg),

              // Split configuration & live member share breakdown.
              ExpenseSplitSection(
                members: _availableSplitMembers,
                includedMembers: _includedMembers,
                method: _splitMethod,
                result: _computeSplit(),
                customControllers: _customControllers,
                percentControllers: _percentControllers,
                onMethodChanged: (next) {
                  setState(() {
                    _splitMethod = next;
                    if (next != SplitMethod.equal) {
                      _autoBalanceValues();
                    }
                  });
                },
                onToggleMember: (member) {
                  setState(() {
                    if (_includedMembers.contains(member)) {
                      if (_includedMembers.length > 1) {
                        _includedMembers.remove(member);
                      }
                    } else {
                      _includedMembers.add(member);
                    }
                    if (_splitMethod != SplitMethod.equal) {
                      _autoBalanceValues();
                    }
                  });
                },
                onValueChanged: () => setState(() {}),
                onAutoBalance: () => setState(_autoBalanceValues),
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

import 'expense_entry.dart';
import 'expense_group.dart';
import 'group_member.dart';
import 'payment_record.dart';

/// Entity scope tabs supported by Splitra's global search.
enum SearchEntityType { all, group, member, expense, transaction }

/// Date range presets for filtering search results.
enum DateRangePreset { all, today, last7Days, last30Days, thisMonth }

/// Amount range presets for filtering expenses and transactions.
enum AmountRangePreset { all, under500, from500To1500, over1500 }

/// Active search query and multi-facet filter criteria.
class SearchFilterCriteria {
  const SearchFilterCriteria({
    this.query = '',
    this.entityType = SearchEntityType.all,
    this.datePreset = DateRangePreset.all,
    this.amountPreset = AmountRangePreset.all,
    this.category,
    this.status,
  });

  final String query;
  final SearchEntityType entityType;
  final DateRangePreset datePreset;
  final AmountRangePreset amountPreset;
  final String? category;
  final String? status;

  int get activeFilterCount {
    var count = 0;
    if (datePreset != DateRangePreset.all) count++;
    if (amountPreset != AmountRangePreset.all) count++;
    if (category != null && category!.isNotEmpty) count++;
    if (status != null && status!.isNotEmpty) count++;
    return count;
  }

  bool get hasAnyFilter =>
      query.trim().isNotEmpty ||
      entityType != SearchEntityType.all ||
      activeFilterCount > 0;

  SearchFilterCriteria copyWith({
    String? query,
    SearchEntityType? entityType,
    DateRangePreset? datePreset,
    AmountRangePreset? amountPreset,
    String? category,
    String? status,
    bool clearCategory = false,
    bool clearStatus = false,
  }) {
    return SearchFilterCriteria(
      query: query ?? this.query,
      entityType: entityType ?? this.entityType,
      datePreset: datePreset ?? this.datePreset,
      amountPreset: amountPreset ?? this.amountPreset,
      category: clearCategory ? null : (category ?? this.category),
      status: clearStatus ? null : (status ?? this.status),
    );
  }
}

/// Unified searchable entry covering groups, members, expenses, and transactions.
class GlobalSearchResult {
  const GlobalSearchResult({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.categoryLabel,
    required this.statusLabel,
    required this.date,
    this.amount,
    this.group,
    this.member,
    this.expense,
    this.payment,
  });

  final String id;
  final SearchEntityType type;
  final String title;
  final String subtitle;
  final String categoryLabel;
  final String statusLabel;
  final DateTime date;
  final double? amount;
  final ExpenseGroup? group;
  final GroupMember? member;
  final ExpenseEntry? expense;
  final PaymentRecord? payment;
}

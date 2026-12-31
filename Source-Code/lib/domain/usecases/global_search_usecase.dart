import '../entities/expense_entry.dart';
import '../entities/expense_group.dart';
import '../entities/group_member.dart';
import '../entities/payment_record.dart';
import '../entities/search_models.dart';

/// Builds a unified index across groups, members, expenses, and transactions,
/// then applies multi-facet filtering by query, type, date, amount, category,
/// and status.
class GlobalSearchUseCase {
  const GlobalSearchUseCase();

  static String _groupCategoryLabel(ExpenseGroupCategory category) =>
      switch (category) {
        ExpenseGroupCategory.trips => 'Trips',
        ExpenseGroupCategory.home => 'Home',
        ExpenseGroupCategory.food => 'Food',
        ExpenseGroupCategory.other => 'Other',
      };

  static String _expenseCategoryLabel(ExpenseCategory category) =>
      switch (category) {
        ExpenseCategory.food => 'Food',
        ExpenseCategory.travel => 'Travel',
        ExpenseCategory.home => 'Home',
        ExpenseCategory.utilities => 'Utilities',
        ExpenseCategory.shopping => 'Shopping',
        ExpenseCategory.entertainment => 'Fun',
        ExpenseCategory.settlement => 'Settlement',
        ExpenseCategory.other => 'Other',
      };

  static String _memberStatusLabel(ParticipationStatus status) =>
      switch (status) {
        ParticipationStatus.active => 'Active',
        ParticipationStatus.pending => 'Pending',
        ParticipationStatus.declined => 'Rejected',
      };

  static String _memberRoleLabel(MemberRole role) => switch (role) {
        MemberRole.admin => 'Admin',
        MemberRole.coAdmin => 'Co-admin',
        MemberRole.member => 'Member',
      };

  /// Indexes all groups, members, expenses, and payment transactions.
  List<GlobalSearchResult> buildIndex({
    required List<ExpenseGroup> groups,
    required List<ExpenseEntry> expenses,
    required List<PaymentRecord> payments,
    DateTime? fallbackDate,
  }) {
    final defaultDate = fallbackDate ?? DateTime.now();
    final results = <GlobalSearchResult>[];

    // 1. Groups
    for (final group in groups) {
      results.add(
        GlobalSearchResult(
          id: group.id,
          type: SearchEntityType.group,
          title: group.name,
          subtitle:
              '${group.memberCount} members • ${group.description.isNotEmpty ? group.description : group.id}',
          categoryLabel: _groupCategoryLabel(group.category),
          statusLabel: group.balance == 0 ? 'Settled' : 'Active',
          date: group.createdAt,
          amount: group.balance.abs(),
          group: group,
        ),
      );

      // 2. Members within each group
      for (final member in group.memberProfiles) {
        final emailPart =
            (member.email != null && member.email!.trim().isNotEmpty)
                ? ' • ${member.email}'
                : '';
        results.add(
          GlobalSearchResult(
            id: '${group.id}-${member.id}',
            type: SearchEntityType.member,
            title: member.name,
            subtitle:
                '${_memberRoleLabel(member.role)} in ${group.name}$emailPart',
            categoryLabel: _memberRoleLabel(member.role),
            statusLabel: _memberStatusLabel(member.status),
            date: member.joinedAt,
            group: group,
            member: member,
          ),
        );
      }
    }

    // 3. Expenses
    for (final expense in expenses) {
      results.add(
        GlobalSearchResult(
          id: expense.id,
          type: SearchEntityType.expense,
          title: expense.title,
          subtitle: '${expense.groupName} • Paid by ${expense.payerName}',
          categoryLabel: _expenseCategoryLabel(expense.category),
          statusLabel: expense.isSettlement ? 'Settled' : 'Paid',
          date: expense.date,
          amount: expense.amount,
          expense: expense,
        ),
      );
    }

    // 4. Transactions (payment records)
    for (final payment in payments) {
      final isPaid = payment.isPaid;
      results.add(
        GlobalSearchResult(
          id: payment.id,
          type: SearchEntityType.transaction,
          title: isPaid
              ? '${payment.memberName} payment'
              : '${payment.memberName} balance due',
          subtitle: isPaid
              ? '${payment.groupName} • ${payment.paymentMethod ?? 'Settled'}'
              : '${payment.groupName} • Remaining ₹${payment.remainingBalance.toStringAsFixed(2)}',
          categoryLabel: 'Payment',
          statusLabel: isPaid ? 'Paid' : 'Pending',
          date: payment.paidAt ?? defaultDate,
          amount: isPaid ? payment.amountDue : payment.remainingBalance,
          payment: payment,
        ),
      );
    }

    results.sort((a, b) => b.date.compareTo(a.date));
    return results;
  }

  /// Extracts sorted unique category labels available across [items].
  List<String> extractCategories(List<GlobalSearchResult> items) {
    final labels = items.map((i) => i.categoryLabel).toSet().toList()..sort();
    return labels;
  }

  /// Extracts sorted unique status labels available across [items].
  List<String> extractStatuses(List<GlobalSearchResult> items) {
    final labels = items.map((i) => i.statusLabel).toSet().toList()..sort();
    return labels;
  }

  /// Applies query and all facet filters to [items].
  List<GlobalSearchResult> applyFilters({
    required List<GlobalSearchResult> items,
    required SearchFilterCriteria criteria,
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final query = criteria.query.trim().toLowerCase();

    return items.where((item) {
      // Scope / entity type filter
      if (criteria.entityType != SearchEntityType.all &&
          item.type != criteria.entityType) {
        return false;
      }

      // Free-text query across core fields
      if (query.isNotEmpty) {
        final matches = item.title.toLowerCase().contains(query) ||
            item.subtitle.toLowerCase().contains(query) ||
            item.id.toLowerCase().contains(query) ||
            item.categoryLabel.toLowerCase().contains(query) ||
            item.statusLabel.toLowerCase().contains(query);
        if (!matches) return false;
      }

      // Date range filter
      if (criteria.datePreset != DateRangePreset.all) {
        final itemDay =
            DateTime(item.date.year, item.date.month, item.date.day);
        final diffDays = today.difference(itemDay).inDays;
        final matchesDate = switch (criteria.datePreset) {
          DateRangePreset.all => true,
          DateRangePreset.today => itemDay == today,
          DateRangePreset.last7Days => diffDays >= 0 && diffDays <= 7,
          DateRangePreset.last30Days => diffDays >= 0 && diffDays <= 30,
          DateRangePreset.thisMonth =>
            item.date.year == reference.year &&
                item.date.month == reference.month,
        };
        if (!matchesDate) return false;
      }

      // Amount range filter (items without monetary amount are excluded when active)
      if (criteria.amountPreset != AmountRangePreset.all) {
        final value = item.amount;
        if (value == null) return false;
        final matchesAmount = switch (criteria.amountPreset) {
          AmountRangePreset.all => true,
          AmountRangePreset.under500 => value < 500,
          AmountRangePreset.from500To1500 => value >= 500 && value <= 1500,
          AmountRangePreset.over1500 => value > 1500,
        };
        if (!matchesAmount) return false;
      }

      // Category filter
      if (criteria.category != null &&
          criteria.category!.isNotEmpty &&
          item.categoryLabel.toLowerCase() !=
              criteria.category!.toLowerCase()) {
        return false;
      }

      // Status filter
      if (criteria.status != null &&
          criteria.status!.isNotEmpty &&
          item.statusLabel.toLowerCase() != criteria.status!.toLowerCase()) {
        return false;
      }

      return true;
    }).toList();
  }
}

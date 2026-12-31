import '../entities/expense_split.dart';

/// Calculated split breakdown and live validation summary.
class SplitCalculationResult {
  const SplitCalculationResult({
    required this.method,
    required this.shares,
    required this.allocatedAmount,
    required this.allocatedPercent,
    required this.isValid,
    this.errorMessage,
  });

  final SplitMethod method;
  final List<MemberSplitShare> shares;
  final double allocatedAmount;
  final double allocatedPercent;
  final bool isValid;
  final String? errorMessage;
}

/// Computes exact, rounding-safe expense splits for equal, custom-amount,
/// and percentage-based splitting modes.
class CalculateExpenseSplit {
  const CalculateExpenseSplit();

  SplitCalculationResult calculate({
    required double totalAmount,
    required List<String> members,
    required SplitMethod method,
    Map<String, double> customAmounts = const {},
    Map<String, double> percentages = const {},
  }) {
    final cleanedMembers =
        members.map((m) => m.trim()).where((m) => m.isNotEmpty).toList();

    if (cleanedMembers.isEmpty) {
      return SplitCalculationResult(
        method: method,
        shares: const [],
        allocatedAmount: 0,
        allocatedPercent: 0,
        isValid: false,
        errorMessage: 'Select at least one member to split with.',
      );
    }

    final safeTotal =
        (totalAmount.isNaN || totalAmount.isInfinite || totalAmount < 0)
            ? 0.0
            : totalAmount;
    final totalPaise = (safeTotal * 100).round();

    return switch (method) {
      SplitMethod.equal => _calculateEqual(
          totalPaise: totalPaise,
          members: cleanedMembers,
        ),
      SplitMethod.custom => _calculateCustom(
          totalPaise: totalPaise,
          members: cleanedMembers,
          customAmounts: customAmounts,
        ),
      SplitMethod.percentage => _calculatePercentage(
          totalPaise: totalPaise,
          members: cleanedMembers,
          percentages: percentages,
        ),
    };
  }

  SplitCalculationResult _calculateEqual({
    required int totalPaise,
    required List<String> members,
  }) {
    final count = members.length;
    final basePaise = totalPaise ~/ count;
    final remainder = totalPaise % count;

    final shares = <MemberSplitShare>[];
    for (var i = 0; i < count; i++) {
      final memberPaise = basePaise + (i < remainder ? 1 : 0);
      final amount = memberPaise / 100.0;
      final pct = totalPaise > 0
          ? ((memberPaise / totalPaise) * 10000).round() / 100.0
          : (10000 / count).round() / 100.0;
      shares.add(
        MemberSplitShare(
          memberName: members[i],
          amount: amount,
          percentage: pct,
        ),
      );
    }

    return SplitCalculationResult(
      method: SplitMethod.equal,
      shares: List.unmodifiable(shares),
      allocatedAmount: totalPaise / 100.0,
      allocatedPercent: 100.0,
      isValid: true,
    );
  }

  SplitCalculationResult _calculateCustom({
    required int totalPaise,
    required List<String> members,
    required Map<String, double> customAmounts,
  }) {
    var allocatedPaise = 0;
    var hasNegative = false;
    final shares = <MemberSplitShare>[];

    for (final member in members) {
      final raw = customAmounts[member] ?? 0.0;
      if (raw < 0) hasNegative = true;
      final safe = (raw.isNaN || raw.isInfinite || raw < 0) ? 0.0 : raw;
      final memberPaise = (safe * 100).round();
      allocatedPaise += memberPaise;

      final pct = totalPaise > 0
          ? ((memberPaise / totalPaise) * 10000).round() / 100.0
          : 0.0;
      shares.add(
        MemberSplitShare(
          memberName: member,
          amount: memberPaise / 100.0,
          percentage: pct,
        ),
      );
    }

    final diffPaise = totalPaise - allocatedPaise;
    final allocatedAmount = allocatedPaise / 100.0;
    final allocatedPercent = totalPaise > 0
        ? ((allocatedPaise / totalPaise) * 10000).round() / 100.0
        : 0.0;

    if (hasNegative) {
      return SplitCalculationResult(
        method: SplitMethod.custom,
        shares: List.unmodifiable(shares),
        allocatedAmount: allocatedAmount,
        allocatedPercent: allocatedPercent,
        isValid: false,
        errorMessage: 'Custom amounts cannot be negative.',
      );
    }

    if (totalPaise > 0 && diffPaise.abs() > 1) {
      final diff = (diffPaise.abs() / 100.0).toStringAsFixed(2);
      return SplitCalculationResult(
        method: SplitMethod.custom,
        shares: List.unmodifiable(shares),
        allocatedAmount: allocatedAmount,
        allocatedPercent: allocatedPercent,
        isValid: false,
        errorMessage: diffPaise > 0
            ? '₹$diff remaining to assign.'
            : 'Assigned amounts exceed total by ₹$diff.',
      );
    }

    return SplitCalculationResult(
      method: SplitMethod.custom,
      shares: List.unmodifiable(shares),
      allocatedAmount: allocatedAmount,
      allocatedPercent: allocatedPercent,
      isValid: true,
    );
  }

  SplitCalculationResult _calculatePercentage({
    required int totalPaise,
    required List<String> members,
    required Map<String, double> percentages,
  }) {
    var totalPct = 0.0;
    var hasNegative = false;
    final rawPaise = <double>[];
    final safePcts = <double>[];

    for (final member in members) {
      final raw = percentages[member] ?? 0.0;
      if (raw < 0) hasNegative = true;
      final safe = (raw.isNaN || raw.isInfinite || raw < 0) ? 0.0 : raw;
      safePcts.add(safe);
      totalPct += safe;
      rawPaise.add(totalPaise * (safe / 100.0));
    }

    final roundedTotalPct = (totalPct * 100).round() / 100.0;
    final pctDiff = 100.0 - roundedTotalPct;
    final isPctBalanced = pctDiff.abs() <= 0.01;

    // Use largest-remainder allocation when percentages balance to 100%.
    final allocatedPaiseList =
        rawPaise.map((value) => value.floor()).toList(growable: false);
    if (totalPaise > 0 && isPctBalanced && !hasNegative) {
      var remaining =
          totalPaise - allocatedPaiseList.fold<int>(0, (a, b) => a + b);
      final order = List<int>.generate(members.length, (i) => i)
        ..sort((a, b) {
          final fracA = rawPaise[a] - rawPaise[a].floor();
          final fracB = rawPaise[b] - rawPaise[b].floor();
          return fracB.compareTo(fracA);
        });
      var idx = 0;
      while (remaining > 0 && order.isNotEmpty) {
        allocatedPaiseList[order[idx % order.length]] += 1;
        remaining--;
        idx++;
      }
      while (remaining < 0 && order.isNotEmpty) {
        final target = order[order.length - 1 - (idx % order.length)];
        if (allocatedPaiseList[target] > 0) {
          allocatedPaiseList[target] -= 1;
          remaining++;
        }
        idx++;
      }
    }

    final shares = <MemberSplitShare>[];
    var allocatedPaiseSum = 0;
    for (var i = 0; i < members.length; i++) {
      final paise = isPctBalanced ? allocatedPaiseList[i] : rawPaise[i].round();
      allocatedPaiseSum += paise;
      shares.add(
        MemberSplitShare(
          memberName: members[i],
          amount: paise / 100.0,
          percentage: (safePcts[i] * 100).round() / 100.0,
        ),
      );
    }

    if (hasNegative) {
      return SplitCalculationResult(
        method: SplitMethod.percentage,
        shares: List.unmodifiable(shares),
        allocatedAmount: allocatedPaiseSum / 100.0,
        allocatedPercent: roundedTotalPct,
        isValid: false,
        errorMessage: 'Percentages cannot be negative.',
      );
    }

    if (!isPctBalanced) {
      final diffStr = pctDiff.abs().toStringAsFixed(1);
      return SplitCalculationResult(
        method: SplitMethod.percentage,
        shares: List.unmodifiable(shares),
        allocatedAmount: allocatedPaiseSum / 100.0,
        allocatedPercent: roundedTotalPct,
        isValid: false,
        errorMessage: pctDiff > 0
            ? '$diffStr% remaining to reach 100%.'
            : 'Percentages exceed 100% by $diffStr%.',
      );
    }

    return SplitCalculationResult(
      method: SplitMethod.percentage,
      shares: List.unmodifiable(shares),
      allocatedAmount: allocatedPaiseSum / 100.0,
      allocatedPercent: roundedTotalPct,
      isValid: true,
    );
  }
}

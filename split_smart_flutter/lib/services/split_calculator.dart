/// Utility for calculating splits and simplifying debts between group members.
class SplitCalculator {
  /// Calculates each member's share of [total] based on [weights] and [mode].
  ///
  /// Supported modes:
  /// - `'equal'`: splits [total] evenly among [weights] keys (values ignored).
  /// - `'percentage'`: splits by percentage weights (must sum to 100).
  /// - `'exact'`: uses exact amounts as weights (must sum to [total]).
  ///
  /// Returns a map of member id/name to their owed amount.
  /// Throws [ArgumentError] for invalid inputs.
  static Map<String, double> calculateCustomSplit(
    double total,
    Map<String, double> weights,
    String mode,
  ) {
    if (total < 0) {
      throw ArgumentError('Total must not be negative.');
    }
    if (weights.isEmpty) {
      throw ArgumentError('Weights must not be empty.');
    }

    switch (mode) {
      case 'equal':
        return _calculateEqual(total, weights.keys.toList());
      case 'percentage':
        return _calculatePercentage(total, weights);
      case 'exact':
        return _calculateExact(total, weights);
      default:
        throw ArgumentError(
          'Unsupported mode "$mode". Use "equal", "percentage", or "exact".',
        );
    }
  }

  /// Minimizes the number of transactions needed to settle [netBalances].
  ///
  /// [netBalances] maps each member to their net balance:
  /// positive = they are owed money, negative = they owe money.
  ///
  /// Returns a list of transactions as maps with keys:
  /// `'from'`, `'to'`, and `'amount'`.
  static List<Map<String, dynamic>> simplifyDebts(
    Map<String, double> netBalances,
  ) {
    const epsilon = 0.01;

    // Separate creditors (positive) and debtors (negative).
    final creditors = <String, double>{};
    final debtors = <String, double>{};

    for (final entry in netBalances.entries) {
      final balance = _round2(entry.value);
      if (balance > epsilon) {
        creditors[entry.key] = balance;
      } else if (balance < -epsilon) {
        debtors[entry.key] = -balance; // store as positive amount owed
      }
    }

    // Sort descending by amount for a deterministic greedy match.
    final creditorList = creditors.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final debtorList = debtors.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final transactions = <Map<String, dynamic>>[];
    var i = 0; // debtor index
    var j = 0; // creditor index

    while (i < debtorList.length && j < creditorList.length) {
      final debtor = debtorList[i];
      final creditor = creditorList[j];
      final amount = _round2(
        debtor.value < creditor.value ? debtor.value : creditor.value,
      );

      if (amount > epsilon) {
        transactions.add({
          'from': debtor.key,
          'to': creditor.key,
          'amount': amount,
        });
      }

      debtorList[i] = MapEntry(debtor.key, _round2(debtor.value - amount));
      creditorList[j] = MapEntry(
        creditor.key,
        _round2(creditor.value - amount),
      );

      if (debtorList[i].value <= epsilon) i++;
      if (creditorList[j].value <= epsilon) j++;
    }

    return transactions;
  }

  static Map<String, double> _calculateEqual(
    double total,
    List<String> members,
  ) {
    final share = _round2(total / members.length);
    final result = <String, double>{};
    var allocated = 0.0;

    for (var i = 0; i < members.length; i++) {
      if (i == members.length - 1) {
        // Assign remainder to last member to avoid rounding drift.
        result[members[i]] = _round2(total - allocated);
      } else {
        result[members[i]] = share;
        allocated = _round2(allocated + share);
      }
    }
    return result;
  }

  static Map<String, double> _calculatePercentage(
    double total,
    Map<String, double> weights,
  ) {
    final sum = weights.values.fold<double>(0, (a, b) => a + b);
    if ((sum - 100).abs() > 0.01) {
      throw ArgumentError(
        'Percentage weights must sum to 100 (got $sum).',
      );
    }

    final result = <String, double>{};
    var allocated = 0.0;
    final entries = weights.entries.toList();

    for (var i = 0; i < entries.length; i++) {
      final entry = entries[i];
      if (entry.value < 0) {
        throw ArgumentError(
          'Percentage for "${entry.key}" must not be negative.',
        );
      }
      if (i == entries.length - 1) {
        result[entry.key] = _round2(total - allocated);
      } else {
        final amount = _round2(total * (entry.value / 100));
        result[entry.key] = amount;
        allocated = _round2(allocated + amount);
      }
    }
    return result;
  }

  static Map<String, double> _calculateExact(
    double total,
    Map<String, double> weights,
  ) {
    final sum = weights.values.fold<double>(0, (a, b) => a + b);
    if ((sum - total).abs() > 0.01) {
      throw ArgumentError(
        'Exact amounts must sum to total ($total), but got $sum.',
      );
    }

    final result = <String, double>{};
    for (final entry in weights.entries) {
      if (entry.value < 0) {
        throw ArgumentError('Amount for "${entry.key}" must not be negative.');
      }
      result[entry.key] = _round2(entry.value);
    }
    return result;
  }

  static double _round2(double value) => double.parse(value.toStringAsFixed(2));
}

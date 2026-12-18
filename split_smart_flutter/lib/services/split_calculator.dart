/// Utility for calculating splits and simplifying debts between group members.
class SplitCalculator {
  /// Amounts strictly below this threshold are treated as rounding dust (₹0.00).
  static const double dustThreshold = 0.01;

  /// Rounds a currency value cleanly to 2 decimal places without `-0.0`.
  static double roundCurrency(double value) {
    final rounded = double.parse(value.toStringAsFixed(2));
    return rounded == 0 ? 0.0 : rounded;
  }

  /// Rounds [value] to 2 decimal places and zeroes dust balances `< 0.01`.
  static double normalizeBalance(double value) {
    final rounded = roundCurrency(value);
    return rounded.abs() < dustThreshold ? 0.0 : rounded;
  }

  /// Returns true when [status] represents a finalized settlement.
  static bool isConfirmedSettlementStatus(String status) {
    final normalized = status.trim().toLowerCase();
    return normalized == 'confirmed' || normalized == 'settled';
  }

  /// Returns true when an expense record is a legacy settlement transfer.
  static bool isSettlementExpense(String title, Iterable<String> splitAmong) {
    if (!title.trim().toLowerCase().startsWith('settlement:')) return false;
    final nonEmpty = splitAmong
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .length;
    return nonEmpty == 1;
  }

  /// Calculates each member's net balance using integer paise arithmetic:
  /// `(Total Paid) - (Total Share Owed) + (Confirmed Settlements Paid) - (Confirmed Settlements Received)`.
  ///
  /// When [activeGroupId] is provided, both [expenses] and [settlements] are
  /// strictly filtered to that group id. Only `'confirmed'` / `'settled'`
  /// settlements reduce balances; `'pending'` and `'paid'` records are ignored.
  ///
  /// Legacy `Settlement:` expense rows are only applied when no matching
  /// confirmed settlement record already covers the same transfer, preventing
  /// double-counting.
  static Map<String, double> calculateNetBalances({
    required List<Map<String, dynamic>> expenses,
    List<Map<String, dynamic>> settlements = const [],
    int? activeGroupId,
  }) {
    final balancesPaise = <String, int>{};
    final displayNames = <String, String>{};
    final confirmedCounts = <String, int>{};

    String registerMember(String raw) {
      final trimmed = raw.trim();
      final key = trimmed.toLowerCase();
      displayNames.putIfAbsent(key, () => trimmed);
      return key;
    }

    // 1. Apply confirmed/settled Settlement records first (source of truth).
    for (final s in settlements) {
      if (activeGroupId != null && s['groupId'] != activeGroupId) continue;
      final status = s['status']?.toString() ?? '';
      if (!isConfirmedSettlementStatus(status)) continue;

      final fromRaw = s['fromMember']?.toString().trim() ?? '';
      final toRaw = s['toMember']?.toString().trim() ?? '';
      final amountPaise = _toPaise((s['amount'] as num?)?.toDouble() ?? 0);
      if (fromRaw.isEmpty || toRaw.isEmpty || amountPaise <= 0) continue;

      final fromKey = registerMember(fromRaw);
      final toKey = registerMember(toRaw);
      if (fromKey == toKey) continue;

      balancesPaise[fromKey] = (balancesPaise[fromKey] ?? 0) + amountPaise;
      balancesPaise[toKey] = (balancesPaise[toKey] ?? 0) - amountPaise;

      final matchKey = '$fromKey->$toKey:$amountPaise';
      confirmedCounts[matchKey] = (confirmedCounts[matchKey] ?? 0) + 1;
    }

    // 2. Apply non-settlement expenses, and only un-matched legacy settlements.
    for (final exp in expenses) {
      if (activeGroupId != null && exp['groupId'] != activeGroupId) continue;

      final rawTitle = exp['title']?.toString() ?? '';
      final rawPayer = exp['paidBy']?.toString().trim() ?? '';
      final rawSplit = (exp['splitAmong'] as Iterable? ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final amountPaise = _toPaise((exp['amount'] as num?)?.toDouble() ?? 0);
      if (rawPayer.isEmpty || rawSplit.isEmpty || amountPaise <= 0) continue;

      if (isSettlementExpense(rawTitle, rawSplit)) {
        final fromKey = registerMember(rawPayer);
        final toKey = registerMember(rawSplit.first);
        if (fromKey == toKey) continue;

        final matchKey = '$fromKey->$toKey:$amountPaise';
        final existing = confirmedCounts[matchKey] ?? 0;
        if (existing > 0) {
          // Already accounted for by a confirmed Settlement record.
          confirmedCounts[matchKey] = existing - 1;
          continue;
        }
        balancesPaise[fromKey] = (balancesPaise[fromKey] ?? 0) + amountPaise;
        balancesPaise[toKey] = (balancesPaise[toKey] ?? 0) - amountPaise;
        continue;
      }

      // Deduplicate split participants case-insensitively while preserving order.
      final splitKeys = <String>[];
      final seenSplit = <String>{};
      for (final member in rawSplit) {
        final key = registerMember(member);
        if (seenSplit.add(key)) {
          splitKeys.add(key);
        }
      }
      if (splitKeys.isEmpty) continue;

      final payerKey = registerMember(rawPayer);
      balancesPaise[payerKey] = (balancesPaise[payerKey] ?? 0) + amountPaise;

      final baseShare = amountPaise ~/ splitKeys.length;
      var allocated = 0;
      for (var i = 0; i < splitKeys.length; i++) {
        final share = i == splitKeys.length - 1
            ? amountPaise - allocated
            : baseShare;
        final key = splitKeys[i];
        balancesPaise[key] = (balancesPaise[key] ?? 0) - share;
        allocated += share;
      }
    }

    final result = <String, double>{};
    for (final entry in balancesPaise.entries) {
      final name = displayNames[entry.key] ?? entry.key;
      result[name] = normalizeBalance(entry.value / 100.0);
    }
    return result;
  }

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
  /// Dust balances strictly less than `0.01` are ignored, and all arithmetic
  /// is performed in integer paise so debts settle cleanly to ₹0.00.
  ///
  /// Returns a list of transactions as maps with keys:
  /// `'from'`, `'to'`, and `'amount'`.
  static List<Map<String, dynamic>> simplifyDebts(
    Map<String, double> netBalances,
  ) {
    // Separate creditors (positive) and debtors (negative) in integer paise.
    final creditors = <String, int>{};
    final debtors = <String, int>{};

    for (final entry in netBalances.entries) {
      final paise = _toPaise(normalizeBalance(entry.value));
      if (paise >= 1) {
        creditors[entry.key] = paise;
      } else if (paise <= -1) {
        debtors[entry.key] = -paise; // store as positive amount owed
      }
    }

    // Sort descending by amount, then ascending by name for determinism.
    int compareEntries(MapEntry<String, int> a, MapEntry<String, int> b) {
      final byValue = b.value.compareTo(a.value);
      return byValue != 0 ? byValue : a.key.compareTo(b.key);
    }

    final creditorList = creditors.entries.toList()..sort(compareEntries);
    final debtorList = debtors.entries.toList()..sort(compareEntries);

    final transactions = <Map<String, dynamic>>[];
    var i = 0; // debtor index
    var j = 0; // creditor index

    while (i < debtorList.length && j < creditorList.length) {
      final debtor = debtorList[i];
      final creditor = creditorList[j];
      final amountPaise = debtor.value < creditor.value
          ? debtor.value
          : creditor.value;

      if (amountPaise >= 1) {
        transactions.add({
          'from': debtor.key,
          'to': creditor.key,
          'amount': roundCurrency(amountPaise / 100.0),
        });
      }

      debtorList[i] = MapEntry(debtor.key, debtor.value - amountPaise);
      creditorList[j] = MapEntry(creditor.key, creditor.value - amountPaise);

      if (debtorList[i].value < 1) i++;
      if (creditorList[j].value < 1) j++;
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

  static double _round2(double value) => roundCurrency(value);

  static int _toPaise(double value) => (roundCurrency(value) * 100).round();
}

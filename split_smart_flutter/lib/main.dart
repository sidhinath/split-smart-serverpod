import 'package:split_smart_client/split_smart_client.dart';
import 'package:flutter/material.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

late Client client;

void main() {
  final url = 'https://splitsmart-sidhinath.api.serverpod.space/';
  client = Client(url)..connectivityMonitor = FlutterConnectivityMonitor();
  runApp(const SplitSmartApp());
}

class SplitSmartApp extends StatefulWidget {
  const SplitSmartApp({super.key});

  @override
  State<SplitSmartApp> createState() => _SplitSmartAppState();
}

class _SplitSmartAppState extends State<SplitSmartApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    const tealAccent = Color(0xFF14B8A6);
    final lightScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0F766E),
      brightness: Brightness.light,
    );
    final darkScheme =
        ColorScheme.fromSeed(
          seedColor: tealAccent,
          brightness: Brightness.dark,
          surface: const Color(0xFF1E293B),
          onSurface: const Color(0xFFF8FAFC),
        ).copyWith(
          primary: tealAccent,
          onPrimary: const Color(0xFF042F2E),
        );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SplitSmart Tracker',
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: lightScheme,
        scaffoldBackgroundColor: const Color(0xFFF3F7F7),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF3F7F7),
          foregroundColor: Color(0xFF0F172A),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE5ECEC)),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF0F766E),
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFA),
          labelStyle: const TextStyle(fontSize: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD7E3E2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD7E3E2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
          ),
        ),
      ),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: darkScheme,
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0F172A),
          foregroundColor: Color(0xFFF8FAFC),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Color(0xFFF8FAFC),
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E293B),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF334155)),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: tealAccent,
          foregroundColor: Color(0xFF042F2E),
          elevation: 2,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF111827),
          labelStyle: const TextStyle(fontSize: 16, color: Color(0xFFCBD5E1)),
          hintStyle: const TextStyle(fontSize: 16, color: Color(0xFF94A3B8)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF334155)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF334155)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: tealAccent, width: 1.5),
          ),
        ),
        dividerColor: const Color(0xFF334155),
        textTheme: ThemeData.dark(useMaterial3: true).textTheme.apply(
          bodyColor: const Color(0xFFF8FAFC),
          displayColor: const Color(0xFFF8FAFC),
        ),
      ),
      home: ExpenseHomePage(
        isDarkMode: _isDarkMode,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  List<Expense> _expenses = [];
  bool _isLoading = true;
  String _selectedGroup = 'All';

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);
    try {
      final list = await client.expense.getExpenses();
      if (!mounted) return;
      setState(() {
        _expenses = list.reversed.toList();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }

  Future<void> _refreshExpensesSilently() async {
    try {
      final list = await client.expense.getExpenses();
      if (!mounted) return;
      setState(() {
        _expenses = list.reversed.toList();
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error refreshing data: $e')),
      );
    }
  }

  Future<void> _loadSampleTripData() async {
    final now = DateTime.now();
    final samples = <Expense>[
      Expense(
        groupName: 'Manali Trip',
        title: 'Hotel Stay',
        amount: 4500,
        paidBy: 'Sidhinath',
        splitAmong: ['Sidhinath', 'Rahul', 'Aman'],
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      Expense(
        groupName: 'Manali Trip',
        title: 'Dinner',
        amount: 1200,
        paidBy: 'Rahul',
        splitAmong: ['Sidhinath', 'Rahul', 'Aman'],
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      Expense(
        groupName: 'Manali Trip',
        title: 'Cab',
        amount: 900,
        paidBy: 'Aman',
        splitAmong: ['Sidhinath', 'Rahul', 'Aman'],
        createdAt: now,
      ),
    ];

    setState(() {
      _expenses = samples.reversed.toList();
      _selectedGroup = 'All';
      _isLoading = false;
    });

    // Best-effort persist so the demo data survives refresh when backend is reachable.
    for (final expense in samples) {
      try {
        await client.expense.addExpense(expense);
      } catch (_) {
        // Keep local sample data visible even if saving fails.
      }
    }
    if (mounted) {
      _refreshExpensesSilently();
    }
  }

  Map<String, double> _calculateBalances(List<Expense> expenses) {
    final Map<String, double> balances = {};
    for (var exp in expenses) {
      if (exp.splitAmong.isEmpty) continue;
      final share = exp.amount / exp.splitAmong.length;
      balances[exp.paidBy] = (balances[exp.paidBy] ?? 0) + exp.amount;
      for (var person in exp.splitAmong) {
        final name = person.trim();
        if (name.isNotEmpty) {
          balances[name] = (balances[name] ?? 0) - share;
        }
      }
    }
    return balances;
  }

  List<_SettlementTransfer> _simplifyDebts(Map<String, double> balances) {
    const epsilon = 0.01;
    final creditors = <_BalanceEntry>[];
    final debtors = <_BalanceEntry>[];

    balances.forEach((name, balance) {
      if (balance > epsilon) {
        creditors.add(_BalanceEntry(name: name, amount: balance));
      } else if (balance < -epsilon) {
        debtors.add(_BalanceEntry(name: name, amount: -balance));
      }
    });

    creditors.sort((a, b) => b.amount.compareTo(a.amount));
    debtors.sort((a, b) => b.amount.compareTo(a.amount));

    final transfers = <_SettlementTransfer>[];
    var i = 0;
    var j = 0;
    var debtorRemaining = i < debtors.length ? debtors[i].amount : 0.0;
    var creditorRemaining = j < creditors.length ? creditors[j].amount : 0.0;

    while (i < debtors.length && j < creditors.length) {
      final amount = debtorRemaining < creditorRemaining
          ? debtorRemaining
          : creditorRemaining;

      if (amount > epsilon) {
        transfers.add(
          _SettlementTransfer(
            from: debtors[i].name,
            to: creditors[j].name,
            amount: amount,
          ),
        );
      }

      debtorRemaining -= amount;
      creditorRemaining -= amount;

      if (debtorRemaining <= epsilon) {
        i++;
        debtorRemaining = i < debtors.length ? debtors[i].amount : 0.0;
      }
      if (creditorRemaining <= epsilon) {
        j++;
        creditorRemaining = j < creditors.length ? creditors[j].amount : 0.0;
      }
    }

    return transfers;
  }

  List<String> _availableGroups() {
    final groups = <String>['All'];
    for (final expense in _expenses) {
      final group = expense.groupName.trim();
      if (group.isNotEmpty && !groups.contains(group)) {
        groups.add(group);
      }
    }
    return groups;
  }

  List<String> _existingMemberNames() {
    final seen = <String>{};
    final names = <String>[];
    for (final expense in _expenses) {
      final candidates = <String>[
        expense.paidBy,
        ...expense.splitAmong,
      ];
      for (final raw in candidates) {
        final name = raw.trim();
        if (name.isEmpty) continue;
        final key = name.toLowerCase();
        if (seen.add(key)) {
          names.add(name);
        }
      }
    }
    names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return names;
  }

  String _computeTopSpender(List<Expense> expenses) {
    if (expenses.isEmpty) return '-';
    final Map<String, double> paidTotals = {};
    for (final exp in expenses) {
      final payer = exp.paidBy.trim();
      if (payer.isEmpty) continue;
      paidTotals[payer] = (paidTotals[payer] ?? 0) + exp.amount;
    }
    if (paidTotals.isEmpty) return '-';
    final topEntry = paidTotals.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );
    return _capitalizeName(topEntry.key);
  }

  String _capitalizeName(String name) {
    return name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  void _setPaidByName(TextEditingController controller, String name) {
    controller.text = name;
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length,
    );
  }

  void _toggleSplitMember(TextEditingController controller, String name) {
    final members = controller.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final existingIndex = members.indexWhere(
      (e) => e.toLowerCase() == name.toLowerCase(),
    );
    if (existingIndex >= 0) {
      members.removeAt(existingIndex);
    } else {
      members.add(name);
    }
    controller.text = members.join(', ');
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length,
    );
  }

  void _showAddExpenseSheet({String initialGroup = 'Manali Trip'}) {
    final groupCtrl = TextEditingController(text: initialGroup);
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final paidByCtrl = TextEditingController();
    final splitAmongCtrl = TextEditingController();
    final existingMembers = _existingMemberNames();

    final sheetTheme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.of(context).viewInsets.bottom;
            final selectedPaidBy = paidByCtrl.text.trim().toLowerCase();
            final selectedSplitMembers = splitAmongCtrl.text
                .split(',')
                .map((e) => e.trim().toLowerCase())
                .where((e) => e.isNotEmpty)
                .toSet();

            return Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD5E3E1),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Add Expense',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: sheetTheme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Enter the details to split this expense with your group.',
                      style: TextStyle(
                        fontSize: 16,
                        color: sheetTheme.colorScheme.onSurface.withValues(
                          alpha: 0.72,
                        ),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: groupCtrl,
                      style: const TextStyle(fontSize: 16),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Group Name',
                        prefixIcon: Icon(Icons.group_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      style: const TextStyle(fontSize: 16),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        prefixIcon: Icon(Icons.receipt_long_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(fontSize: 16),
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Amount',
                        prefixIcon: Icon(Icons.currency_rupee),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: paidByCtrl,
                      style: const TextStyle(fontSize: 16),
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Paid By',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    if (existingMembers.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Quick pick',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: sheetTheme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: existingMembers.map((name) {
                          final isSelected =
                              selectedPaidBy == name.toLowerCase();
                          return ActionChip(
                            label: Text(name),
                            onPressed: () {
                              setSheetState(() {
                                _setPaidByName(paidByCtrl, name);
                              });
                            },
                            backgroundColor: isSelected
                                ? const Color(0xFFE6F4F2)
                                : Colors.white,
                            side: BorderSide(
                              color: isSelected
                                  ? const Color(0xFF0F766E)
                                  : const Color(0xFFD7E3E2),
                            ),
                            labelStyle: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? const Color(0xFF0F766E)
                                  : const Color(0xFF334155),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextField(
                      controller: splitAmongCtrl,
                      style: const TextStyle(fontSize: 16),
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Split Between (comma-separated)',
                        hintText: 'Rahul, Aman, Sidhinath',
                        prefixIcon: Icon(Icons.people_alt_outlined),
                      ),
                    ),
                    if (existingMembers.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Tap to add/remove people',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: sheetTheme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: existingMembers.map((name) {
                          final isSelected = selectedSplitMembers.contains(
                            name.toLowerCase(),
                          );
                          return ActionChip(
                            label: Text(name),
                            onPressed: () {
                              setSheetState(() {
                                _toggleSplitMember(splitAmongCtrl, name);
                              });
                            },
                            avatar: Icon(
                              isSelected
                                  ? Icons.check_circle
                                  : Icons.add_circle_outline,
                              size: 18,
                              color: isSelected
                                  ? sheetTheme.colorScheme.primary
                                  : sheetTheme.colorScheme.onSurface.withValues(
                                      alpha: 0.7,
                                    ),
                            ),
                            backgroundColor: isSelected
                                ? (sheetTheme.brightness == Brightness.dark
                                      ? const Color(0xFF134E4A)
                                      : const Color(0xFFE6F4F2))
                                : sheetTheme.colorScheme.surface,
                            side: BorderSide(
                              color: isSelected
                                  ? sheetTheme.colorScheme.primary
                                  : sheetTheme.dividerColor,
                            ),
                            labelStyle: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? sheetTheme.colorScheme.primary
                                  : sheetTheme.colorScheme.onSurface,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final amount =
                              double.tryParse(amountCtrl.text.trim()) ?? 0;
                          final members = splitAmongCtrl.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList();

                          if (titleCtrl.text.trim().isEmpty ||
                              amount <= 0 ||
                              paidByCtrl.text.trim().isEmpty ||
                              members.isEmpty) {
                            return;
                          }

                          final newExpense = Expense(
                            groupName: groupCtrl.text.trim(),
                            title: titleCtrl.text.trim(),
                            amount: amount,
                            paidBy: paidByCtrl.text.trim(),
                            splitAmong: members,
                            createdAt: DateTime.now(),
                          );

                          Navigator.pop(context);
                          setState(() {
                            _expenses.insert(0, newExpense);
                          });

                          try {
                            await client.expense.addExpense(newExpense);
                            // Refresh silently to sync server-generated fields (like id).
                            if (mounted) {
                              _refreshExpensesSilently();
                            }
                          } catch (e) {
                            if (!mounted) return;
                            setState(() {
                              _expenses.remove(newExpense);
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Failed to save expense: $e'),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: sheetTheme.colorScheme.primary,
                          foregroundColor: sheetTheme.colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Save Expense'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final groups = _availableGroups();
    final selectedGroup = groups.contains(_selectedGroup)
        ? _selectedGroup
        : 'All';
    final filteredExpenses = selectedGroup == 'All'
        ? _expenses
        : _expenses
              .where((expense) => expense.groupName.trim() == selectedGroup)
              .toList();
    final totalSpend = filteredExpenses.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
    final balances = _calculateBalances(filteredExpenses);
    final balanceEntries = balances.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final settlementTransfers = _simplifyDebts(balances);

    // KPI helpers
    final totalBills = filteredExpenses.length;
    final groupsCount = (groups.isNotEmpty && groups.first == 'All')
        ? (groups.length - 1)
        : groups.length;
    final topSpender = _computeTopSpender(filteredExpenses);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFF10B981)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x330F766E),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('SplitSmart'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode
                ? 'Switch to light mode'
                : 'Switch to dark mode',
            icon: Icon(
              widget.isDarkMode
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
              size: 28,
            ),
            onPressed: widget.onToggleTheme,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              tooltip: 'Refresh',
              icon: const Icon(Icons.refresh_rounded, size: 28),
              onPressed: _loadExpenses,
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 850;

                      // Empty-state content shared by both layouts
                      Widget emptyStateContent() {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF134E4A)
                                    : const Color(0xFFE6F4F2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(
                                Icons.receipt_long_outlined,
                                size: 36,
                                color: colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              selectedGroup == 'All'
                                  ? 'No expenses yet'
                                  : 'No expenses in this group',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              selectedGroup == 'All'
                                  ? 'Add your first expense to see balances and settlements.'
                                  : 'Try another group or add a new expense for $selectedGroup.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16,
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.72,
                                ),
                                height: 1.4,
                              ),
                            ),
                            if (selectedGroup == 'All' &&
                                _expenses.isEmpty) ...[
                              const SizedBox(height: 20),
                              Container(
                                width: double.infinity,
                                constraints: const BoxConstraints(
                                  maxWidth: 420,
                                ),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isDark
                                        ? const Color(0xFF334155)
                                        : const Color(0xFFBFE3DD),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDark ? 0.18 : 0.04,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.auto_awesome_rounded,
                                          size: 18,
                                          color: colorScheme.primary,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Demo for judges',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: colorScheme.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Load a sample Manali Trip to preview balances and settlement suggestions instantly.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 15,
                                        height: 1.4,
                                        color: colorScheme.onSurface.withValues(
                                          alpha: 0.76,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed: _loadSampleTripData,
                                        icon: const Icon(
                                          Icons.auto_fix_high_rounded,
                                        ),
                                        label: const Text(
                                          'Load Sample Trip Data',
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: colorScheme.primary,
                                          side: BorderSide(
                                            color: isDark
                                                ? const Color(0xFF2DD4BF)
                                                : const Color(0xFF0F766E),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                          ),
                                          textStyle: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Adds 3 expenses (Hotel, Dinner, Cab) for Sidhinath, Rahul & Aman.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 15,
                                        color: colorScheme.onSurface.withValues(
                                          alpha: 0.68,
                                        ),
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        );
                      }

                      // Build a single expense tile with its delete handler
                      Widget expenseTile(Expense exp) {
                        return _ExpenseTile(
                          expense: exp,
                          onDelete: () async {
                            final removedIndex = _expenses.indexWhere(
                              (e) => identical(e, exp),
                            );
                            final fallbackIndex = removedIndex >= 0
                                ? removedIndex
                                : _expenses.indexOf(exp);
                            final idx = fallbackIndex;
                            if (idx < 0) return;

                            final removedExpense = _expenses[idx];
                            setState(() {
                              _expenses.removeAt(idx);
                            });

                            try {
                              await client.expense.deleteExpense(
                                removedExpense,
                              );
                            } catch (e) {
                              if (!mounted) return;
                              setState(() {
                                final insertIndex = idx <= _expenses.length
                                    ? idx
                                    : _expenses.length;
                                _expenses.insert(
                                  insertIndex,
                                  removedExpense,
                                );
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Failed to delete expense: $e',
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      }

                      // Expenses list used by the desktop right column
                      Widget expensesListWidget() {
                        if (filteredExpenses.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: emptyStateContent(),
                            ),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            96,
                          ),
                          itemCount: filteredExpenses.length,
                          itemBuilder: (context, index) =>
                              expenseTile(filteredExpenses[index]),
                        );
                      }

                      // Groups chips widget
                      Widget groupsChipsWidget() {
                        return SizedBox(
                          height: 48,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: groups.length + 1,
                            separatorBuilder: (context, index) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              if (index == groups.length) {
                                return ActionChip(
                                  avatar: Icon(
                                    Icons.group_add_outlined,
                                    size: 18,
                                    color: colorScheme.primary,
                                  ),
                                  label: const Text('+ New Group'),
                                  onPressed: () =>
                                      _showAddExpenseSheet(initialGroup: ''),
                                  backgroundColor: isDark
                                      ? const Color(0xFF1E293B)
                                      : Colors.white,
                                  side: BorderSide(
                                    color: isDark
                                        ? const Color(0xFF334155)
                                        : const Color(0xFFBFE3DD),
                                  ),
                                  labelStyle: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.primary,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                );
                              }

                              final group = groups[index];
                              final count = group == 'All'
                                  ? _expenses.length
                                  : _expenses
                                        .where(
                                          (e) => e.groupName.trim() == group,
                                        )
                                        .length;
                              final isSelected = group == selectedGroup;
                              return ChoiceChip(
                                label: Text('$group ($count)'),
                                selected: isSelected,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedGroup = group;
                                  });
                                },
                                showCheckmark: false,
                                labelStyle: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? (isDark
                                            ? const Color(0xFF042F2E)
                                            : Colors.white)
                                      : colorScheme.primary,
                                ),
                                backgroundColor: isDark
                                    ? const Color(0xFF1E293B)
                                    : Colors.white,
                                selectedColor: colorScheme.primary,
                                side: BorderSide(
                                  color: isSelected
                                      ? colorScheme.primary
                                      : (isDark
                                            ? const Color(0xFF334155)
                                            : const Color(0xFFBFE3DD)),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              );
                            },
                          ),
                        );
                      }

                      // Section header shared by both layouts
                      Widget sectionHeaderWidget() {
                        return Row(
                          children: [
                            Expanded(
                              child: Text(
                                selectedGroup == 'All'
                                    ? 'Recent expenses'
                                    : '$selectedGroup expenses',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF134E4A)
                                    : const Color(0xFFE6F4F2),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${filteredExpenses.length} items',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isDark
                                      ? const Color(0xFF99F6E4)
                                      : const Color(0xFF0F766E),
                                ),
                              ),
                            ),
                          ],
                        );
                      }

                      if (!isWide) {
                        // Mobile: one scrollable single-column ListView
                        return ListView(
                          padding: const EdgeInsets.fromLTRB(0, 8, 0, 96),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                12,
                              ),
                              child: _SummaryCard(
                                totalSpend: totalSpend,
                                balanceEntries: balanceEntries,
                                selectedGroup: selectedGroup,
                                settlementTransfers: settlementTransfers,
                                expenses: filteredExpenses,
                                showSettlements: true,
                                showWhoPaysWhom: true,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                8,
                              ),
                              child: groupsChipsWidget(),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                20,
                                8,
                                20,
                                10,
                              ),
                              child: sectionHeaderWidget(),
                            ),
                            if (filteredExpenses.isEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: emptyStateContent(),
                              )
                            else
                              ...filteredExpenses.map(
                                (exp) => Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: expenseTile(exp),
                                ),
                              ),
                          ],
                        );
                      }

                      // Wide / Bento 2-column layout
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Left column (flex 4)
                            Expanded(
                              flex: 4,
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.only(right: 12),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _SummaryCard(
                                      totalSpend: totalSpend,
                                      balanceEntries: balanceEntries,
                                      selectedGroup: selectedGroup,
                                      settlementTransfers: settlementTransfers,
                                      expenses: filteredExpenses,
                                      showSettlements: false,
                                      showWhoPaysWhom: false,
                                    ),
                                    const SizedBox(height: 12),
                                    IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: _MiniKpiCard(
                                              title: 'Total Bills',
                                              value: '$totalBills',
                                              icon: Icons.receipt_long_rounded,
                                              isDark: isDark,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: _MiniKpiCard(
                                              title: 'Groups',
                                              value: '$groupsCount',
                                              icon: Icons.group_rounded,
                                              isDark: isDark,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: _MiniKpiCard(
                                              title: 'Top Payer',
                                              value: topSpender,
                                              icon: Icons.emoji_events_rounded,
                                              isDark: isDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    _WhoPaysWhomCard(
                                      settlementTransfers: settlementTransfers,
                                      balanceEntries: balanceEntries,
                                      isDark: isDark,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Right column (flex 6)
                            Expanded(
                              flex: 6,
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: groupsChipsWidget(),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      4,
                                      8,
                                      4,
                                      10,
                                    ),
                                    child: sectionHeaderWidget(),
                                  ),
                                  Expanded(child: expensesListWidget()),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddExpenseSheet,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Expense',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _BalanceEntry {
  _BalanceEntry({required this.name, required this.amount});

  final String name;
  double amount;
}

class _SettlementTransfer {
  const _SettlementTransfer({
    required this.from,
    required this.to,
    required this.amount,
  });

  final String from;
  final String to;
  final double amount;
}

class _CategoryBreakdown {
  const _CategoryBreakdown({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  final String label;
  final double amount;
  final Color color;
  final IconData icon;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.totalSpend,
    required this.balanceEntries,
    required this.selectedGroup,
    required this.settlementTransfers,
    required this.expenses,
    this.showSettlements = true,
    this.showWhoPaysWhom = true,
  });

  final double totalSpend;
  final List<MapEntry<String, double>> balanceEntries;
  final String selectedGroup;
  final List<_SettlementTransfer> settlementTransfers;
  final List<Expense> expenses;
  final bool showSettlements;
  final bool showWhoPaysWhom;

  String _categoryForTitle(String title) {
    final t = title.toLowerCase();
    if (t.contains('food') ||
        t.contains('dinner') ||
        t.contains('lunch') ||
        t.contains('breakfast') ||
        t.contains('cafe') ||
        t.contains('meal') ||
        t.contains('restaurant')) {
      return 'Food';
    }
    if (t.contains('cab') ||
        t.contains('uber') ||
        t.contains('fuel') ||
        t.contains('travel') ||
        t.contains('taxi') ||
        t.contains('bus') ||
        t.contains('train') ||
        t.contains('flight')) {
      return 'Travel';
    }
    if (t.contains('hotel') ||
        t.contains('room') ||
        t.contains('rent') ||
        t.contains('stay') ||
        t.contains('airbnb')) {
      return 'Stay';
    }
    return 'Other';
  }

  List<_CategoryBreakdown> _buildCategoryBreakdown() {
    final totals = <String, double>{
      'Stay': 0,
      'Food': 0,
      'Travel': 0,
      'Other': 0,
    };
    for (final exp in expenses) {
      final cat = _categoryForTitle(exp.title);
      totals[cat] = (totals[cat] ?? 0) + exp.amount;
    }
    return [
      _CategoryBreakdown(
        label: 'Stay',
        amount: totals['Stay'] ?? 0,
        color: const Color(0xFFA78BFA),
        icon: Icons.home_rounded,
      ),
      _CategoryBreakdown(
        label: 'Food',
        amount: totals['Food'] ?? 0,
        color: const Color(0xFFF59E0B),
        icon: Icons.restaurant_rounded,
      ),
      _CategoryBreakdown(
        label: 'Travel',
        amount: totals['Travel'] ?? 0,
        color: const Color(0xFF38BDF8),
        icon: Icons.directions_car_rounded,
      ),
      _CategoryBreakdown(
        label: 'Other',
        amount: totals['Other'] ?? 0,
        color: const Color(0xFF34D399),
        icon: Icons.receipt_long_rounded,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final breakdown = _buildCategoryBreakdown();
    final totalForBreakdown = breakdown.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
    final visibleBreakdown = breakdown
        .where((item) => item.amount > 0)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF115E59)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'SplitSmart Tracker',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                child: Text(
                  selectedGroup,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Total Spend',
            style: TextStyle(
              color: Color(0xFFD7F3EF),
              fontSize: 18,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '₹${totalSpend.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            selectedGroup == 'All'
                ? 'Track shared expenses and settle up with clarity.'
                : 'Showing balances for $selectedGroup only.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 16,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Spending Breakdown',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                totalForBreakdown > 0 ? 'By category' : 'No data yet',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: SizedBox(
              height: 14,
              child: totalForBreakdown <= 0
                  ? Container(
                      color: Colors.white.withValues(alpha: 0.16),
                    )
                  : Row(
                      children: visibleBreakdown.map((item) {
                        final flex = ((item.amount / totalForBreakdown) * 1000)
                            .round()
                            .clamp(1, 1000);
                        return Expanded(
                          flex: flex,
                          child: Container(color: item.color),
                        );
                      }).toList(),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: breakdown.map((item) {
              final percent = totalForBreakdown <= 0
                  ? 0
                  : ((item.amount / totalForBreakdown) * 100).round();
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: item.color,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      item.icon,
                      size: 15,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${item.label} $percent%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '₹${item.amount.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          if (showSettlements) ...[
            const SizedBox(height: 22),
            const Text(
              'Settlements',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (balanceEntries.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Text(
                  selectedGroup == 'All'
                      ? 'No balances yet. Add an expense to see who owes what.'
                      : 'No balances for this group yet.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: balanceEntries.map((entry) {
                  final isPositive = entry.value >= 0;
                  final amount = entry.value.abs().toStringAsFixed(2);
                  final label = isPositive
                      ? '${entry.key} gets ₹$amount'
                      : '${entry.key} owes ₹$amount';
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isPositive
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFFEE2E2),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isPositive
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFFFCA5A5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isPositive
                              ? Icons.arrow_downward_rounded
                              : Icons.arrow_upward_rounded,
                          size: 18,
                          color: isPositive
                              ? const Color(0xFF166534)
                              : const Color(0xFF991B1B),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: isPositive
                                ? const Color(0xFF166534)
                                : const Color(0xFF991B1B),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
          if (showWhoPaysWhom) ...[
            const SizedBox(height: 20),
            const Text(
              'Who Pays Whom',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            if (settlementTransfers.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
                child: Text(
                  balanceEntries.isEmpty
                      ? 'No suggested payments yet.'
                      : 'All settled. No payments needed.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              )
            else
              Column(
                children: settlementTransfers.map((transfer) {
                  final amount = transfer.amount % 1 == 0
                      ? transfer.amount.toStringAsFixed(0)
                      : transfer.amount.toStringAsFixed(2);
                  return Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.swap_horiz_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${transfer.from} → ${transfer.to}: ₹$amount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
          ],
        ],
      ),
    );
  }
}

class _MiniKpiCard extends StatelessWidget {
  const _MiniKpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.isDark,
  });

  final String title;
  final String value;
  final IconData icon;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF134E4A) : const Color(0xFFE6F4F2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: isDark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E),
              size: 20,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _WhoPaysWhomCard extends StatelessWidget {
  const _WhoPaysWhomCard({
    required this.settlementTransfers,
    required this.balanceEntries,
    required this.isDark,
  });

  final List<_SettlementTransfer> settlementTransfers;
  final List<MapEntry<String, double>> balanceEntries;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Who Pays Whom (Simplified)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          if (settlementTransfers.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Text(
                balanceEntries.isEmpty
                    ? 'No suggested payments yet.'
                    : 'All settled. No payments needed.',
                style: TextStyle(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            )
          else
            Column(
              children: settlementTransfers.map((transfer) {
                final amount = transfer.amount % 1 == 0
                    ? transfer.amount.toStringAsFixed(0)
                    : transfer.amount.toStringAsFixed(2);
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF134E4A)
                              : const Color(0xFFE6F4F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.swap_horiz_rounded,
                          color: isDark
                              ? const Color(0xFF5EEAD4)
                              : const Color(0xFF0F766E),
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${transfer.from} → ${transfer.to}: ₹$amount',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({
    required this.expense,
    required this.onDelete,
  });

  final Expense expense;
  final Future<void> Function() onDelete;

  IconData _categoryIcon(String title) {
    final t = title.toLowerCase();
    if (t.contains('food') || t.contains('dinner') || t.contains('lunch')) {
      return Icons.restaurant_rounded;
    }
    if (t.contains('cab') ||
        t.contains('uber') ||
        t.contains('fuel') ||
        t.contains('travel')) {
      return Icons.directions_car_rounded;
    }
    if (t.contains('hotel') || t.contains('room') || t.contains('rent')) {
      return Icons.home_rounded;
    }
    return Icons.receipt_long_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final splitCount = expense.splitAmong
        .where((e) => e.trim().isNotEmpty)
        .length;
    final perPerson = splitCount == 0 ? 0.0 : expense.amount / splitCount;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF134E4A)
                    : const Color(0xFFEAF7F5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF115E59)
                      : const Color(0xFFD3EBE7),
                ),
              ),
              child: Icon(
                _categoryIcon(expense.title),
                color: isDark
                    ? const Color(0xFF5EEAD4)
                    : const Color(0xFF0F766E),
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expense.title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurface,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF134E4A)
                                        : const Color(0xFFF0FDFA),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF115E59)
                                          : const Color(0xFF99F6E4),
                                    ),
                                  ),
                                  child: Text(
                                    expense.groupName,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? const Color(0xFF5EEAD4)
                                          : const Color(0xFF0F766E),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF0F172A)
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF334155)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Text(
                                    '₹${perPerson.toStringAsFixed(0)}/person',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.78),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '₹${expense.amount.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Paid by ${expense.paidBy}',
                    style: TextStyle(
                      fontSize: 16,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.9),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Split: ${expense.splitAmong.join(", ")}',
                    style: TextStyle(
                      fontSize: 16,
                      color: theme.colorScheme.onSurface.withValues(
                        alpha: 0.72,
                      ),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Delete expense',
              icon: const Icon(Icons.delete_outline_rounded),
              color: const Color(0xFFDC2626),
              iconSize: 26,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

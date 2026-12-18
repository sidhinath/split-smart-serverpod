import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:split_smart_client/split_smart_client.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart' show client;
import '../services/active_group_store.dart';
import '../services/split_calculator.dart';
import '../utils/export_helper.dart';
import '../utils/payment_share_helper.dart';
import '../widgets/category_pie_chart.dart';
import 'group_entry_screen.dart';

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({
    super.key,
    required this.group,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final ActiveGroup group;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  static const _upiPrefsPrefix = 'upi_id_';
  List<Expense> _expenses = [];
  List<MemberProfile> _members = [];
  List<Settlement> _settlements = [];
  final Set<String> _busyTransferKeys = {};
  bool _isLoading = true;
  String _selectedGroup = 'All';

  @override
  void initState() {
    super.initState();
    _loadSavedUpiIds();
    _loadExpenses();
    _loadMembers();
    _loadSettlements();
  }

  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);
    try {
      final list = await client.expense.getExpenses(groupId: widget.group.id);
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

  Future<void> _loadMembers() async {
    try {
      final list = await client.expense.getMembers(widget.group.id);
      if (!mounted) return;
      setState(() {
        _members = list;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading members: $e')),
      );
    }
  }

  Future<void> _loadSettlements() async {
    try {
      final list = await client.expense.getSettlements(widget.group.id);
      if (!mounted) return;
      setState(() {
        _settlements = list;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading settlements: $e')),
      );
    }
  }

  void _upsertSettlement(Settlement settlement) {
    final index = _settlements.indexWhere(
      (s) => s.id != null && s.id == settlement.id,
    );
    if (index >= 0) {
      _settlements[index] = settlement;
    } else {
      _settlements.add(settlement);
    }
  }

  Future<void> _refreshExpensesSilently() async {
    try {
      final list = await client.expense.getExpenses(groupId: widget.group.id);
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
        groupId: widget.group.id,
        groupName: 'Manali Trip',
        title: 'Hotel Stay',
        amount: 4500,
        paidBy: 'Sidhinath',
        splitAmong: ['Sidhinath', 'Rahul', 'Aman'],
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      Expense(
        groupId: widget.group.id,
        groupName: 'Manali Trip',
        title: 'Dinner',
        amount: 1200,
        paidBy: 'Rahul',
        splitAmong: ['Sidhinath', 'Rahul', 'Aman'],
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
      Expense(
        groupId: widget.group.id,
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

  Map<String, double> _calculateBalances(
    List<Expense> expenses,
    List<Settlement> settlements,
  ) {
    return SplitCalculator.calculateNetBalances(
      activeGroupId: widget.group.id,
      expenses: expenses
          .map(
            (e) => {
              'groupId': e.groupId,
              'title': e.title,
              'amount': e.amount,
              'paidBy': e.paidBy,
              'splitAmong': e.splitAmong,
            },
          )
          .toList(),
      settlements: settlements
          .map(
            (s) => {
              'groupId': s.groupId,
              'fromMember': s.fromMember,
              'toMember': s.toMember,
              'amount': s.amount,
              'status': s.status,
            },
          )
          .toList(),
    );
  }

  final Map<String, String> _upiIds = {};

  Future<void> _loadSavedUpiIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final loaded = <String, String>{};
      for (final key in prefs.getKeys()) {
        if (!key.startsWith(_upiPrefsPrefix)) continue;
        final value = prefs.getString(key);
        if (value == null || value.trim().isEmpty) continue;
        loaded[key.substring(_upiPrefsPrefix.length)] = value;
      }
      if (!mounted || loaded.isEmpty) return;
      setState(() {
        _upiIds.addAll(loaded);
      });
    } catch (_) {
      // Ignore local-storage read issues; user can re-enter UPI IDs.
    }
  }

  Future<void> _persistUpiId(String normalizedName, String upiId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('$_upiPrefsPrefix$normalizedName', upiId);
    } catch (_) {
      // Keep in-memory value even if persistence fails.
    }
  }

  Settlement? _findActiveSettlement(
    String from,
    String to,
    double amount,
    List<Settlement> settlements,
  ) {
    final fromKey = from.trim().toLowerCase();
    final toKey = to.trim().toLowerCase();
    final roundedAmount = SplitCalculator.roundCurrency(amount);
    Settlement? pendingMatch;
    Settlement? paidMatch;
    for (final s in settlements) {
      if (s.groupId != widget.group.id) continue;
      if (SplitCalculator.isConfirmedSettlementStatus(s.status)) continue;
      if (s.fromMember.trim().toLowerCase() != fromKey) continue;
      if (s.toMember.trim().toLowerCase() != toKey) continue;
      final sAmount = SplitCalculator.roundCurrency(s.amount);
      if ((sAmount - roundedAmount).abs() >= SplitCalculator.dustThreshold) {
        continue;
      }
      if (s.status.trim().toLowerCase() == 'paid') {
        paidMatch = s;
      } else {
        pendingMatch = s;
      }
    }
    return paidMatch ?? pendingMatch;
  }

  List<_SettlementTransfer> _simplifyDebts(
    Map<String, double> balances,
    List<Settlement> settlements,
  ) {
    final simplified = SplitCalculator.simplifyDebts(balances);
    return simplified.map((t) {
      final from = t['from'] as String;
      final to = t['to'] as String;
      final amount = SplitCalculator.roundCurrency(
        (t['amount'] as num).toDouble(),
      );
      final matching = _findActiveSettlement(from, to, amount, settlements);
      return _SettlementTransfer(
        from: from,
        to: to,
        amount: amount,
        settlement: matching,
      );
    }).toList();
  }

  Future<String?> _getOrPromptUpiId(String payeeName) async {
    final key = payeeName.trim().toLowerCase();
    final existing = _upiIds[key];
    if (existing != null && existing.isNotEmpty) return existing;

    final controller = TextEditingController(text: existing ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('UPI ID for $payeeName'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Receiver UPI ID',
              hintText: 'name@upi',
              helperText: 'Saved on this device for next time.',
              prefixIcon: Icon(Icons.account_balance_wallet_outlined),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isEmpty) return;
                Navigator.pop(dialogContext, value);
              },
              child: const Text('Save & Continue'),
            ),
          ],
        );
      },
    );

    if (result == null || result.trim().isEmpty) return null;
    final trimmed = result.trim();
    _upiIds[key] = trimmed;
    await _persistUpiId(key, trimmed);
    return trimmed;
  }

  bool get _isDesktopPlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  Future<void> _showUpiFallbackDialog({
    required String upiId,
    required String payeeName,
    required double amount,
    required String upiUri,
  }) async {
    if (!mounted) return;
    final amountLabel = amount % 1 == 0
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: const Text('Pay via UPI'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Pay $payeeName ₹$amountLabel',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: SelectableText(
                    upiId,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await Clipboard.setData(ClipboardData(text: upiId));
                      if (!dialogContext.mounted) return;
                      messenger.showSnackBar(
                        const SnackBar(content: Text('UPI ID copied')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy UPI ID'),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Open your UPI app and paste this ID to pay.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _payViaUpi(_SettlementTransfer transfer) async {
    final upiId = await _getOrPromptUpiId(transfer.to);
    if (upiId == null) return;

    final group = _selectedGroup == 'All' ? 'SplitSmart' : _selectedGroup;
    final note = 'Settlement: ${transfer.from} to ${transfer.to} ($group)';
    final uriString = generateUpiUri(
      upiId,
      transfer.to,
      transfer.amount,
      note,
    );
    final uri = Uri.parse(uriString);

    if (_isDesktopPlatform) {
      await _showUpiFallbackDialog(
        upiId: upiId,
        payeeName: transfer.to,
        amount: transfer.amount,
        upiUri: uriString,
      );
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await _showUpiFallbackDialog(
          upiId: upiId,
          payeeName: transfer.to,
          amount: transfer.amount,
          upiUri: uriString,
        );
      }
    } catch (_) {
      await _showUpiFallbackDialog(
        upiId: upiId,
        payeeName: transfer.to,
        amount: transfer.amount,
        upiUri: uriString,
      );
    }
  }

  Future<void> _shareSummary(
    List<_SettlementTransfer> transfers,
    List<Expense> expenses,
    double totalSpend,
  ) async {
    final group = _selectedGroup == 'All' ? widget.group.name : _selectedGroup;
    final debtMaps = transfers
        .map(
          (t) => {
            'from': t.from,
            'to': t.to,
            'amount': t.amount,
          },
        )
        .toList();
    final expenseMaps = expenses
        .map(
          (e) => {
            'title': e.title,
            'amount': e.amount,
            'paidBy': e.paidBy,
            'splitAmong': e.splitAmong,
          },
        )
        .toList();
    final url = formatWhatsAppSummary(
      group,
      debtMaps,
      expenses: expenseMaps,
      totalSpend: totalSpend,
    );
    final uri = Uri.parse(url);

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open WhatsApp.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open WhatsApp share: $e')),
      );
    }
  }

  Future<void> _markTransferAsPaid(_SettlementTransfer transfer) async {
    final key = transfer.key;
    if (_busyTransferKeys.contains(key)) return;

    final note = await showDialog<String?>(
      context: context,
      builder: (_) => _MarkAsPaidDialog(transfer: transfer),
    );
    if (note == null || !mounted) return;
    final utrNote = note.trim().isEmpty ? null : note.trim();

    setState(() => _busyTransferKeys.add(key));
    try {
      var settlementId = transfer.settlementId;
      if (settlementId == null) {
        final created = await client.expense.createSettlement(
          Settlement(
            groupId: widget.group.id,
            fromMember: transfer.from,
            toMember: transfer.to,
            amount: transfer.amount,
            status: 'pending',
          ),
        );
        settlementId = created.id;
        if (settlementId == null) {
          throw Exception('Server did not return a settlement id.');
        }
        if (mounted) {
          setState(() => _upsertSettlement(created));
        }
      }

      final updated = await client.expense.markAsPaid(settlementId, utrNote);
      if (!mounted) return;
      setState(() {
        _upsertSettlement(updated);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Marked as paid. Waiting for confirmation.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to mark as paid: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _busyTransferKeys.remove(key));
      }
    }
  }

  Future<void> _confirmTransferReceipt(_SettlementTransfer transfer) async {
    final key = transfer.key;
    final settlementId = transfer.settlementId;
    if (_busyTransferKeys.contains(key) || settlementId == null) return;

    setState(() => _busyTransferKeys.add(key));
    try {
      final confirmed = await client.expense.confirmReceipt(settlementId);
      if (!mounted) return;
      setState(() {
        _upsertSettlement(confirmed);
      });
      await _loadSettlements();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Payment confirmed from ${transfer.from} to ${transfer.to}.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to confirm payment: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _busyTransferKeys.remove(key));
      }
    }
  }

  List<String> _availableGroups([List<Expense>? source]) {
    final groups = <String>['All'];
    final list =
        source ?? _expenses.where((e) => e.groupId == widget.group.id).toList();
    for (final expense in list) {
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
      if (expense.groupId != widget.group.id) continue;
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
    final Map<String, String> displayNames = {};
    for (final exp in expenses) {
      if (exp.groupId != widget.group.id) continue;
      if (SplitCalculator.isSettlementExpense(exp.title, exp.splitAmong)) {
        continue;
      }
      final payer = exp.paidBy.trim();
      if (payer.isEmpty) continue;
      final key = payer.toLowerCase();
      displayNames.putIfAbsent(key, () => payer);
      paidTotals[key] = SplitCalculator.roundCurrency(
        (paidTotals[key] ?? 0) + SplitCalculator.roundCurrency(exp.amount),
      );
    }
    if (paidTotals.isEmpty) return '-';
    final topEntry = paidTotals.entries.reduce(
      (a, b) => a.value >= b.value ? a : b,
    );
    return _capitalizeName(displayNames[topEntry.key] ?? topEntry.key);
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

  void _showAddExpenseSheet() {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final paidByCtrl = TextEditingController();
    final splitAmongCtrl = TextEditingController();
    final existingMembers = _existingMemberNames();
    var splitMode = 'equal'; // equal | percentage | exact
    final weightCtrls = <String, TextEditingController>{};

    List<String> parseMembers() => splitAmongCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    void syncWeightCtrls(List<String> members) {
      final keys = members.toSet();
      weightCtrls.removeWhere((k, v) {
        if (!keys.contains(k)) {
          v.dispose();
          return true;
        }
        return false;
      });
      for (final m in members) {
        weightCtrls.putIfAbsent(m, () => TextEditingController());
      }
    }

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
            final members = parseMembers();
            syncWeightCtrls(members);
            final selectedSplitMembers = members
                .map((e) => e.toLowerCase())
                .toSet();
            final amount = double.tryParse(amountCtrl.text.trim()) ?? 0;

            Map<String, double> computedShares = {};
            String? splitError;
            if (members.isNotEmpty && amount > 0) {
              try {
                final weights = <String, double>{
                  for (final m in members)
                    m: splitMode == 'equal'
                        ? 1.0
                        : (double.tryParse(weightCtrls[m]?.text.trim() ?? '') ??
                              0.0),
                };
                computedShares = SplitCalculator.calculateCustomSplit(
                  amount,
                  weights,
                  splitMode,
                );
              } catch (e) {
                splitError = e.toString().replaceFirst(
                  'Invalid argument(s): ',
                  '',
                );
              }
            }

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
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: sheetTheme.brightness == Brightness.dark
                            ? const Color(0xFF134E4A)
                            : const Color(0xFFE6F4F2),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: sheetTheme.brightness == Brightness.dark
                              ? const Color(0xFF115E59)
                              : const Color(0xFF99F6E4),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.group_rounded,
                            size: 18,
                            color: sheetTheme.brightness == Brightness.dark
                                ? const Color(0xFF5EEAD4)
                                : const Color(0xFF0F766E),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.group.name,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: sheetTheme.brightness == Brightness.dark
                                    ? const Color(0xFF5EEAD4)
                                    : const Color(0xFF0F766E),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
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
                      onChanged: (_) => setSheetState(() {}),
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
                    const SizedBox(height: 18),
                    Text(
                      'Split Mode',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: sheetTheme.colorScheme.onSurface.withValues(
                          alpha: 0.72,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'equal', label: Text('Equal')),
                        ButtonSegment(
                          value: 'percentage',
                          label: Text('Percentage'),
                        ),
                        ButtonSegment(value: 'exact', label: Text('Exact')),
                      ],
                      selected: {splitMode},
                      onSelectionChanged: (selection) {
                        setSheetState(() {
                          splitMode = selection.first;
                        });
                      },
                      showSelectedIcon: false,
                    ),
                    if (splitMode != 'equal' && members.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        splitMode == 'percentage'
                            ? 'Enter percentage for each person (total 100).'
                            : 'Enter exact amount for each person (total = amount).',
                        style: TextStyle(
                          fontSize: 14,
                          color: sheetTheme.colorScheme.onSurface.withValues(
                            alpha: 0.72,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...members.map((m) {
                        final ctrl = weightCtrls[m]!;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TextField(
                            controller: ctrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => setSheetState(() {}),
                            decoration: InputDecoration(
                              labelText: splitMode == 'percentage'
                                  ? '$m (%)'
                                  : '$m (₹)',
                              prefixIcon: Icon(
                                splitMode == 'percentage'
                                    ? Icons.percent
                                    : Icons.currency_rupee,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                    if (computedShares.isNotEmpty && splitError == null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDFA),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF99F6E4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Split preview',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF0F766E),
                              ),
                            ),
                            const SizedBox(height: 6),
                            ...computedShares.entries.map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  '${e.key}: ₹${e.value.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF134E4A),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (splitError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        splitError,
                        style: const TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 14,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final amountVal =
                              double.tryParse(amountCtrl.text.trim()) ?? 0;
                          final membersNow = parseMembers();

                          if (titleCtrl.text.trim().isEmpty ||
                              amountVal <= 0 ||
                              paidByCtrl.text.trim().isEmpty ||
                              membersNow.isEmpty) {
                            return;
                          }

                          Map<String, double> shares;
                          try {
                            final weights = <String, double>{
                              for (final m in membersNow)
                                m: splitMode == 'equal'
                                    ? 1.0
                                    : (double.tryParse(
                                            weightCtrls[m]?.text.trim() ?? '',
                                          ) ??
                                          0.0),
                            };
                            shares = SplitCalculator.calculateCustomSplit(
                              amountVal,
                              weights,
                              splitMode,
                            );
                          } catch (e) {
                            setSheetState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceFirst(
                                    'Invalid argument(s): ',
                                    '',
                                  ),
                                ),
                              ),
                            );
                            return;
                          }

                          // Persist: equal uses the native splitAmong list.
                          // Percentage/exact are persisted as one row per member
                          // (amount = that member's share) so balances stay correct
                          // without changing the server schema.
                          final expensesToSave = <Expense>[];
                          final groupName = widget.group.name.trim().isEmpty
                              ? 'General'
                              : widget.group.name.trim();
                          final baseTitle = titleCtrl.text.trim();
                          final payer = paidByCtrl.text.trim();
                          final now = DateTime.now();

                          if (splitMode == 'equal') {
                            expensesToSave.add(
                              Expense(
                                groupId: widget.group.id,
                                groupName: groupName,
                                title: baseTitle,
                                amount: amountVal,
                                paidBy: payer,
                                splitAmong: membersNow,
                                createdAt: now,
                              ),
                            );
                          } else {
                            for (final entry in shares.entries) {
                              if (entry.value <= 0) continue;
                              expensesToSave.add(
                                Expense(
                                  groupId: widget.group.id,
                                  groupName: groupName,
                                  title: '$baseTitle ($splitMode split)',
                                  amount: entry.value,
                                  paidBy: payer,
                                  splitAmong: [entry.key],
                                  createdAt: now,
                                ),
                              );
                            }
                          }

                          final messenger = ScaffoldMessenger.of(context);
                          Navigator.pop(context);
                          setState(() {
                            for (final e in expensesToSave.reversed) {
                              _expenses.insert(0, e);
                            }
                          });

                          for (final exp in expensesToSave) {
                            try {
                              await client.expense.addExpense(exp);
                            } catch (e) {
                              if (!mounted) return;
                              setState(() {
                                _expenses.remove(exp);
                              });
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text('Failed to save expense: $e'),
                                ),
                              );
                            }
                          }
                          if (mounted) _refreshExpensesSilently();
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
    final groupExpenses = _expenses
        .where((expense) => expense.groupId == widget.group.id)
        .toList();
    final groupSettlements = _settlements
        .where((settlement) => settlement.groupId == widget.group.id)
        .toList();
    final groups = _availableGroups(groupExpenses);
    final selectedGroup = groups.contains(_selectedGroup)
        ? _selectedGroup
        : 'All';
    final filteredExpenses = selectedGroup == 'All'
        ? groupExpenses
        : groupExpenses
              .where((expense) => expense.groupName.trim() == selectedGroup)
              .toList();
    final nonSettlementExpenses = filteredExpenses
        .where(
          (exp) => !SplitCalculator.isSettlementExpense(
            exp.title,
            exp.splitAmong,
          ),
        )
        .toList();
    final totalSpend = SplitCalculator.roundCurrency(
      nonSettlementExpenses.fold<double>(
        0,
        (sum, item) => sum + SplitCalculator.roundCurrency(item.amount),
      ),
    );
    final balances = _calculateBalances(filteredExpenses, groupSettlements);
    final balanceEntries = balances.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final settlementTransfers = _simplifyDebts(balances, groupSettlements);

    // KPI helpers
    final totalBills = nonSettlementExpenses.length;
    final groupsCount = (groups.isNotEmpty && groups.first == 'All')
        ? (groups.length - 1)
        : groups.length;
    final topSpender = _computeTopSpender(nonSettlementExpenses);

    return Scaffold(
      appBar: AppBar(
        title: Row(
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
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SplitSmart',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                  Text(
                    widget.group.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Export CSV',
            icon: const Icon(Icons.file_download_outlined, size: 28),
            onPressed: () => exportExpensesToCsv(_expenses),
          ),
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
              onPressed: () {
                _loadExpenses();
                _loadSettlements();
              },
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(54),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.copy_all_outlined, size: 16),
                  label: Text(
                    widget.group.code,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                  labelPadding: const EdgeInsets.only(left: 2, right: 6),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  tooltip: 'Copy group code',
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: widget.group.code),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Group code copied'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${_members.length} ${_members.length == 1 ? 'member' : 'members'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () async {
                    await ActiveGroupStore.clear();
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => GroupEntryScreen(
                          isDarkMode: widget.isDarkMode,
                          onToggleTheme: widget.onToggleTheme,
                          autoOpenStoredGroup: false,
                        ),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: const Text(
                    'Switch Group',
                    maxLines: 1,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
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
                              ScaffoldMessenger.of(this.context).showSnackBar(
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
                                  onPressed: _showAddExpenseSheet,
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
                                  ? groupExpenses.length
                                  : groupExpenses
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
                                expenses: nonSettlementExpenses,
                                onMarkAsPaid: _markTransferAsPaid,
                                onConfirmReceived: _confirmTransferReceipt,
                                busyTransferKeys: _busyTransferKeys,
                                onPayUpi: _payViaUpi,
                                onShareSummary: () => _shareSummary(
                                  settlementTransfers,
                                  nonSettlementExpenses,
                                  totalSpend,
                                ),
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
                                      expenses: nonSettlementExpenses,
                                      onMarkAsPaid: _markTransferAsPaid,
                                      onConfirmReceived:
                                          _confirmTransferReceipt,
                                      busyTransferKeys: _busyTransferKeys,
                                      onShareSummary: () => _shareSummary(
                                        settlementTransfers,
                                        nonSettlementExpenses,
                                        totalSpend,
                                      ),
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
                                    CategoryPieChart(
                                      expenses: nonSettlementExpenses,
                                      activeGroupId: widget.group.id,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Right column (flex 6)
                            Expanded(
                              flex: 6,
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.only(bottom: 96),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: groupsChipsWidget(),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: _WhoPaysWhomCard(
                                        settlementTransfers:
                                            settlementTransfers,
                                        balanceEntries: balanceEntries,
                                        isDark: isDark,
                                        onMarkAsPaid: _markTransferAsPaid,
                                        onConfirmReceived:
                                            _confirmTransferReceipt,
                                        busyTransferKeys: _busyTransferKeys,
                                        onPayUpi: _payViaUpi,
                                        onShareSummary: () => _shareSummary(
                                          settlementTransfers,
                                          nonSettlementExpenses,
                                          totalSpend,
                                        ),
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
                                    if (filteredExpenses.isEmpty)
                                      emptyStateContent()
                                    else
                                      ...filteredExpenses.map(expenseTile),
                                  ],
                                ),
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

class _SettlementTransfer {
  const _SettlementTransfer({
    required this.from,
    required this.to,
    required this.amount,
    this.settlement,
  });

  final String from;
  final String to;
  final double amount;
  final Settlement? settlement;

  int? get settlementId => settlement?.id;
  String get status => settlement?.status ?? 'pending';
  String? get utrNote => settlement?.utrNote;
  bool get isPaid => status == 'paid';
  String get key =>
      '${from.trim().toLowerCase()}->${to.trim().toLowerCase()}:${amount.toStringAsFixed(2)}';
}

String _formatTransferAmount(double amount) {
  return amount % 1 == 0
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);
}

class _MarkAsPaidDialog extends StatefulWidget {
  const _MarkAsPaidDialog({required this.transfer});

  final _SettlementTransfer transfer;

  @override
  State<_MarkAsPaidDialog> createState() => _MarkAsPaidDialogState();
}

class _MarkAsPaidDialogState extends State<_MarkAsPaidDialog> {
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amountLabel = _formatTransferAmount(widget.transfer.amount);

    return AlertDialog(
      title: const Text(
        'Mark as Paid',
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.transfer.from} → ${widget.transfer.to}: ₹$amountLabel',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              style: const TextStyle(fontSize: 16),
              decoration: const InputDecoration(
                labelText: 'UPI Ref / Note (optional)',
                hintText: 'e.g. 412345678901 or cash',
                prefixIcon: Icon(Icons.receipt_long_outlined),
              ),
              onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            minimumSize: const Size(0, 44),
          ),
          child: const Text(
            'Cancel',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(_noteController.text.trim()),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            minimumSize: const Size(0, 44),
          ),
          child: const Text(
            'Mark as Paid',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _SettlementTransferRow extends StatelessWidget {
  const _SettlementTransferRow({
    required this.transfer,
    required this.onMarkAsPaid,
    required this.onConfirmReceived,
    this.onPayUpi,
    this.onDarkCard = false,
    this.isDark = false,
    this.isBusy = false,
  });

  final _SettlementTransfer transfer;
  final Future<void> Function(_SettlementTransfer transfer) onMarkAsPaid;
  final Future<void> Function(_SettlementTransfer transfer) onConfirmReceived;
  final Future<void> Function(_SettlementTransfer transfer)? onPayUpi;
  final bool onDarkCard;
  final bool isDark;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = _formatTransferAmount(transfer.amount);
    final isPaid = transfer.isPaid;
    final note = transfer.utrNote?.trim();

    final containerColor = onDarkCard
        ? Colors.white.withValues(alpha: 0.12)
        : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC));
    final borderColor = onDarkCard
        ? Colors.white.withValues(alpha: 0.16)
        : theme.dividerColor;
    final textColor = onDarkCard ? Colors.white : theme.colorScheme.onSurface;
    final subtleTextColor = onDarkCard
        ? Colors.white.withValues(alpha: 0.85)
        : theme.colorScheme.onSurface.withValues(alpha: 0.72);
    final leadingBg = onDarkCard
        ? Colors.white.withValues(alpha: 0.16)
        : (isDark ? const Color(0xFF134E4A) : const Color(0xFFE6F4F2));
    final leadingFg = onDarkCard
        ? Colors.white
        : (isDark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E));

    final pendingBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: onDarkCard || !isDark
            ? const Color(0xFFFEF3C7)
            : const Color(0xFF78350F).withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: onDarkCard || !isDark
              ? const Color(0xFFF59E0B)
              : const Color(0xFFFBBF24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: 18,
            color: onDarkCard || !isDark
                ? const Color(0xFF92400E)
                : const Color(0xFFFDE68A),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Pending Confirmation',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: onDarkCard || !isDark
                    ? const Color(0xFF92400E)
                    : const Color(0xFFFDE68A),
              ),
            ),
          ),
        ],
      ),
    );

    final spinnerColor = onDarkCard
        ? const Color(0xFF0F766E)
        : theme.colorScheme.onPrimary;

    final actionWidgets = <Widget>[
      if (isPaid)
        ElevatedButton.icon(
          onPressed: isBusy ? null : () => onConfirmReceived(transfer),
          icon: isBusy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.check_circle_outline_rounded, size: 20),
          label: const Text(
            'Confirm Received',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF15803D),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF15803D).withValues(
              alpha: 0.6,
            ),
            disabledForegroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        )
      else ...[
        if (onPayUpi != null)
          OutlinedButton.icon(
            onPressed: isBusy ? null : () => onPayUpi!(transfer),
            icon: const Icon(Icons.account_balance_wallet_outlined, size: 18),
            label: const Text(
              'Pay UPI',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: onDarkCard
                  ? Colors.white
                  : theme.colorScheme.primary,
              side: BorderSide(
                color: onDarkCard
                    ? Colors.white.withValues(alpha: 0.55)
                    : theme.colorScheme.primary.withValues(alpha: 0.6),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              minimumSize: const Size(0, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ElevatedButton(
          onPressed: isBusy ? null : () => onMarkAsPaid(transfer),
          style: ElevatedButton.styleFrom(
            backgroundColor: onDarkCard
                ? Colors.white
                : theme.colorScheme.primary,
            foregroundColor: onDarkCard
                ? const Color(0xFF0F766E)
                : theme.colorScheme.onPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            minimumSize: const Size(0, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: isBusy
              ? SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: spinnerColor,
                  ),
                )
              : const Text(
                  'Mark as Paid',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
        ),
      ],
    ];

    final leadingIcon = Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: leadingBg,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(
        isPaid ? Icons.hourglass_top_rounded : Icons.swap_horiz_rounded,
        color: leadingFg,
        size: 20,
      ),
    );

    final routeText = Text(
      '${transfer.from} → ${transfer.to}',
      style: TextStyle(
        color: textColor,
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
    );

    final amountText = Text(
      '₹$amount',
      style: TextStyle(
        color: textColor,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useWideRow = isPaid
              ? constraints.maxWidth >= 660
              : constraints.maxWidth >= 500;

          if (useWideRow) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                leadingIcon,
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      routeText,
                      if (isPaid && note != null && note.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          'Ref / Note: $note',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: subtleTextColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                amountText,
                if (isPaid) ...[
                  const SizedBox(width: 12),
                  pendingBadge,
                ],
                const SizedBox(width: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: actionWidgets,
                ),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  leadingIcon,
                  const SizedBox(width: 10),
                  Expanded(child: routeText),
                  const SizedBox(width: 8),
                  amountText,
                ],
              ),
              if (isPaid) ...[
                const SizedBox(height: 10),
                pendingBadge,
                if (note != null && note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Ref / Note: $note',
                    style: TextStyle(
                      color: subtleTextColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: actionWidgets,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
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
    required this.onMarkAsPaid,
    required this.onConfirmReceived,
    this.busyTransferKeys = const {},
    this.onPayUpi,
    this.onShareSummary,
    this.showSettlements = true,
    this.showWhoPaysWhom = true,
  });

  final double totalSpend;
  final List<MapEntry<String, double>> balanceEntries;
  final String selectedGroup;
  final List<_SettlementTransfer> settlementTransfers;
  final List<Expense> expenses;
  final Future<void> Function(_SettlementTransfer transfer) onMarkAsPaid;
  final Future<void> Function(_SettlementTransfer transfer) onConfirmReceived;
  final Set<String> busyTransferKeys;
  final Future<void> Function(_SettlementTransfer transfer)? onPayUpi;
  final VoidCallback? onShareSummary;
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
      if (SplitCalculator.isSettlementExpense(exp.title, exp.splitAmong)) {
        continue;
      }
      final amount = SplitCalculator.roundCurrency(exp.amount);
      if (amount <= 0) continue;
      final cat = _categoryForTitle(exp.title);
      totals[cat] = SplitCalculator.roundCurrency((totals[cat] ?? 0) + amount);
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
              if (onShareSummary != null)
                IconButton(
                  tooltip: 'Share summary on WhatsApp',
                  onPressed: onShareSummary,
                  icon: const Icon(Icons.share_rounded, color: Colors.white),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                ),
              if (onShareSummary != null) const SizedBox(width: 8),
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
                  final normalized = SplitCalculator.normalizeBalance(
                    entry.value,
                  );
                  final isSettled = normalized == 0.0;
                  final isPositive = normalized > 0;
                  final amount = normalized.abs().toStringAsFixed(2);
                  final label = isSettled
                      ? '${entry.key} settled'
                      : (isPositive
                            ? '${entry.key} gets ₹$amount'
                            : '${entry.key} owes ₹$amount');
                  final bgColor = isSettled
                      ? const Color(0xFFE2E8F0)
                      : (isPositive
                            ? const Color(0xFFDCFCE7)
                            : const Color(0xFFFEE2E2));
                  final borderColor = isSettled
                      ? const Color(0xFFCBD5E1)
                      : (isPositive
                            ? const Color(0xFF86EFAC)
                            : const Color(0xFFFCA5A5));
                  final fgColor = isSettled
                      ? const Color(0xFF334155)
                      : (isPositive
                            ? const Color(0xFF166534)
                            : const Color(0xFF991B1B));
                  final icon = isSettled
                      ? Icons.check_circle_outline_rounded
                      : (isPositive
                            ? Icons.arrow_downward_rounded
                            : Icons.arrow_upward_rounded);
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 18, color: fgColor),
                        const SizedBox(width: 8),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: fgColor,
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
                  return _SettlementTransferRow(
                    transfer: transfer,
                    onMarkAsPaid: onMarkAsPaid,
                    onConfirmReceived: onConfirmReceived,
                    onPayUpi: onPayUpi,
                    onDarkCard: true,
                    isBusy: busyTransferKeys.contains(transfer.key),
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
    required this.onMarkAsPaid,
    required this.onConfirmReceived,
    this.busyTransferKeys = const {},
    this.onPayUpi,
    this.onShareSummary,
  });

  final List<_SettlementTransfer> settlementTransfers;
  final List<MapEntry<String, double>> balanceEntries;
  final bool isDark;
  final Future<void> Function(_SettlementTransfer transfer) onMarkAsPaid;
  final Future<void> Function(_SettlementTransfer transfer) onConfirmReceived;
  final Set<String> busyTransferKeys;
  final Future<void> Function(_SettlementTransfer transfer)? onPayUpi;
  final VoidCallback? onShareSummary;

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
          Row(
            children: [
              Expanded(
                child: Text(
                  'Who Pays Whom (Simplified)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              if (onShareSummary != null)
                IconButton(
                  tooltip: 'Share summary on WhatsApp',
                  onPressed: onShareSummary,
                  icon: Icon(
                    Icons.share_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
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
                return _SettlementTransferRow(
                  transfer: transfer,
                  onMarkAsPaid: onMarkAsPaid,
                  onConfirmReceived: onConfirmReceived,
                  onPayUpi: onPayUpi,
                  onDarkCard: false,
                  isDark: isDark,
                  isBusy: busyTransferKeys.contains(transfer.key),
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

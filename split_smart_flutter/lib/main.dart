import 'package:split_smart_client/split_smart_client.dart';
import 'package:flutter/material.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

late Client client;

void main() {
  final url = 'https://' + 'splitsmart-sidhinath.api.serverpod.space/';
  client = Client(url)
    ..connectivityMonitor = FlutterConnectivityMonitor();
  runApp(const SplitSmartApp());
}


class SplitSmartApp extends StatelessWidget {
  const SplitSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SplitSmart Tracker',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ExpenseHomePage(),
    );
  }
}

class ExpenseHomePage extends StatefulWidget {
  const ExpenseHomePage({super.key});

  @override
  State<ExpenseHomePage> createState() => _ExpenseHomePageState();
}

class _ExpenseHomePageState extends State<ExpenseHomePage> {
  List<Expense> _expenses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);
    try {
      final list = await client.expense.getExpenses();
      setState(() {
        _expenses = list.reversed.toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  Map<String, double> _calculateBalances() {
    final Map<String, double> balances = {};
    for (var exp in _expenses) {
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

  void _showAddExpenseDialog() {
    final groupCtrl = TextEditingController(text: 'Manali Trip');
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final paidByCtrl = TextEditingController();
    final splitAmongCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('नया खर्चा जोड़ें (Add Expense)'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: groupCtrl,
                decoration: const InputDecoration(labelText: 'ग्रुप / ट्रिप का नाम'),
              ),
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'खर्चा (जैसे: Dinner, Cab)'),
              ),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'रकम (₹ Amount)'),
              ),
              TextField(
                controller: paidByCtrl,
                decoration: const InputDecoration(labelText: 'किसने पे किया (Paid By)'),
              ),
              TextField(
                controller: splitAmongCtrl,
                decoration: const InputDecoration(
                  labelText: 'किस-किस में बंटेगा (कॉमा लगाएं)',
                  hintText: 'Rahul, Aman, Sidhinath',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('रद्द करें'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(amountCtrl.text) ?? 0;
              final members = splitAmongCtrl.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList();

              if (titleCtrl.text.isEmpty ||
                  amount <= 0 ||
                  paidByCtrl.text.isEmpty ||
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
              await client.expense.addExpense(newExpense);
              _loadExpenses();
            },
            child: const Text('सेव करें'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSpend =
        _expenses.fold<double>(0, (sum, item) => sum + item.amount);
    final balances = _calculateBalances();

    return Scaffold(
      appBar: AppBar(
        title: const Text('SplitSmart - Expense Tracker'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadExpenses,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Card(
                  margin: const EdgeInsets.all(12),
                  color: Colors.teal.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'कुल खर्चा (Total Spend): ₹${totalSpend.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const Divider(),
                        const Text('किसका कितना हिसाब है:',
                            style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        if (balances.isEmpty)
                          const Text(
                              'अभी कोई हिसाब नहीं है। नीचे + बटन से खर्चा जोड़ें।'),
                        ...balances.entries.map((entry) {
                          final isPositive = entry.value >= 0;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text(
                              isPositive
                                  ? '• ${entry.key} को ₹${entry.value.toStringAsFixed(2)} वापस मिलेंगे'
                                  : '• ${entry.key} को ₹${entry.value.abs().toStringAsFixed(2)} देने हैं',
                              style: TextStyle(
                                color: isPositive
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _expenses.isEmpty
                      ? const Center(child: Text('कोई खर्चा दर्ज नहीं है'))
                      : ListView.builder(
                          itemCount: _expenses.length,
                          itemBuilder: (context, index) {
                            final exp = _expenses[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.teal,
                                  child: Text(
                                    exp.paidBy[0].toUpperCase(),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                title: Text('${exp.title} (${exp.groupName})'),
                                subtitle: Text(
                                  'Paid by ${exp.paidBy} • Split: ${exp.splitAmong.join(", ")}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '₹${exp.amount.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline,
                                          color: Colors.red),
                                      onPressed: () async {
                                        await client.expense.deleteExpense(exp);
                                        _loadExpenses();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
//Use code with caution.
),
],
),
floatingActionButton: FloatingActionButton.extended(
onPressed: _showAddExpenseDialog,
icon: const Icon(Icons.add),
label: const Text('Add Expense'),
),
);
}
}
import 'package:flutter_test/flutter_test.dart';
import 'package:split_smart/utils/payment_share_helper.dart';

void main() {
  test('formats full WhatsApp summary without emojis or broken arrows', () {
    final text = buildWhatsAppSummaryText(
      'Manali Trip',
      [
        {'from': 'Aman', 'to': 'Sidhinath', 'amount': 1300},
        {'from': 'Rahul', 'to': 'Sidhinath', 'amount': 1000.5},
      ],
      expenses: [
        {
          'title': 'Hotel Stay',
          'amount': 4500,
          'paidBy': 'Sidhinath',
          'splitAmong': ['Sidhinath', 'Rahul', 'Aman'],
        },
        {
          'title': 'Dinner',
          'amount': 1200,
          'paidBy': 'Rahul',
          'splitAmong': ['Sidhinath', 'Rahul', 'Aman'],
        },
      ],
      totalSpend: 5700,
    );

    expect(text, contains('*SplitSmart Summary — Manali Trip*'));
    expect(text, contains('Total Spend: ₹5700.00'));
    expect(text, contains('*Expense Breakdown:*'));
    expect(text, contains('• Hotel Stay — ₹4500.00'));
    expect(text, contains('Paid by Sidhinath | Split: Sidhinath, Rahul, Aman'));
    expect(text, contains('• Dinner — ₹1200.00'));
    expect(text, contains('Paid by Rahul | Split: Sidhinath, Rahul, Aman'));
    expect(text, contains('*Who Pays Whom:*'));
    expect(text, contains('• Aman -> Sidhinath: ₹1300.00'));
    expect(text, contains('• Rahul -> Sidhinath: ₹1000.50'));
    expect(text, contains('Total transactions: 2'));
    expect(text, endsWith('Shared via SplitSmart'));
    expect(text, isNot(contains('\uFFFD')));
    expect(text, isNot(contains('→')));

    final url = formatWhatsAppSummary(
      'Manali Trip',
      [
        {'from': 'Aman', 'to': 'Sidhinath', 'amount': 1300},
      ],
      expenses: [
        {
          'title': 'Hotel Stay',
          'amount': 4500,
          'paidBy': 'Sidhinath',
          'splitAmong': ['Sidhinath', 'Rahul', 'Aman'],
        },
      ],
      totalSpend: 4500,
    );
    expect(url, startsWith('https://wa.me/?text='));
    final decoded = Uri.decodeComponent(
      url.substring('https://wa.me/?text='.length),
    );
    expect(decoded, contains('*SplitSmart Summary — Manali Trip*'));
    expect(decoded, contains('• Aman -> Sidhinath: ₹1300.00'));
  });
}

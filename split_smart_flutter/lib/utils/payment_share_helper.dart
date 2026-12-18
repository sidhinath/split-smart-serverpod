/// Generates a UPI payment URI for collecting a payment.
///
/// Returns a standard `upi://pay` URI with the payee address, name, amount,
/// currency (INR), and transaction note.
///
/// The [amount] is formatted to two decimal places. [payeeName] and [note]
/// are URI-encoded to produce a valid URI.
String generateUpiUri(
  String upiId,
  String payeeName,
  double amount,
  String note,
) {
  final encodedPayeeName = Uri.encodeComponent(payeeName);
  final encodedNote = Uri.encodeComponent(note);
  final formattedAmount = amount.toStringAsFixed(2);

  return 'upi://pay?pa=$upiId'
      '&pn=$encodedPayeeName'
      '&am=$formattedAmount'
      '&cu=INR'
      '&tn=$encodedNote';
}

/// Builds the plain-text WhatsApp summary message for a group.
///
/// [simplifiedDebts] should contain maps with keys `from` (String),
/// `to` (String), and `amount` (num), such as the output of
/// `SplitCalculator.simplifyDebts`.
///
/// [expenses] should contain maps with keys `title` (String), `amount` (num),
/// `paidBy` (String), and `splitAmong` (`List<String>` or `String`).
String buildWhatsAppSummaryText(
  String groupName,
  List<Map<String, dynamic>> simplifiedDebts, {
  List<Map<String, dynamic>> expenses = const [],
  double? totalSpend,
}) {
  final computedTotal =
      totalSpend ??
      expenses.fold<double>(
        0,
        (sum, exp) => sum + _parseAmount(exp['amount']),
      );

  final buffer = StringBuffer();
  buffer.writeln('*SplitSmart Summary — $groupName*');
  buffer.writeln('Total Spend: ₹${_formatAmount(computedTotal)}');
  buffer.writeln('--------------------------------');
  buffer.writeln();

  buffer.writeln('*Expense Breakdown:*');
  if (expenses.isEmpty) {
    buffer.writeln('• No expenses recorded yet.');
  } else {
    for (final exp in expenses) {
      final rawTitle = exp['title']?.toString().trim() ?? '';
      final title = rawTitle.isEmpty ? 'Untitled Expense' : rawTitle;
      final amount = _formatAmount(exp['amount']);
      final rawPaidBy = exp['paidBy']?.toString().trim() ?? '';
      final paidBy = rawPaidBy.isEmpty ? 'Unknown' : rawPaidBy;
      final splitLabel = _formatSplitAmong(exp['splitAmong']);

      buffer.writeln('• $title — ₹$amount');
      buffer.writeln('  Paid by $paidBy | Split: $splitLabel');
    }
  }

  buffer.writeln();
  buffer.writeln('*Who Pays Whom:*');
  if (simplifiedDebts.isEmpty) {
    buffer.writeln('• All settled up! No pending payments.');
  } else {
    for (final debt in simplifiedDebts) {
      final from = debt['from']?.toString() ?? 'Unknown';
      final to = debt['to']?.toString() ?? 'Unknown';
      final amount = _formatAmount(debt['amount']);
      buffer.writeln('• $from -> $to: ₹$amount');
    }
    buffer.writeln('Total transactions: ${simplifiedDebts.length}');
  }

  buffer.write('\nShared via SplitSmart');
  return buffer.toString();
}

/// Formats a WhatsApp-ready share URL containing a group expense and
/// settlement summary.
///
/// Returns a `https://wa.me/?text=...` URL that can be opened with a URL
/// launcher.
String formatWhatsAppSummary(
  String groupName,
  List<Map<String, dynamic>> simplifiedDebts, {
  List<Map<String, dynamic>> expenses = const [],
  double? totalSpend,
}) {
  final message = buildWhatsAppSummaryText(
    groupName,
    simplifiedDebts,
    expenses: expenses,
    totalSpend: totalSpend,
  );
  return 'https://wa.me/?text=${Uri.encodeComponent(message)}';
}

String _formatSplitAmong(dynamic splitAmong) {
  if (splitAmong is Iterable) {
    final cleaned = splitAmong
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return cleaned.isEmpty ? 'None' : cleaned.join(', ');
  }
  final text = splitAmong?.toString().trim() ?? '';
  return text.isEmpty ? 'None' : text;
}

double _parseAmount(dynamic amount) {
  if (amount is num) return amount.toDouble();
  return double.tryParse(amount?.toString() ?? '') ?? 0;
}

String _formatAmount(dynamic amount) {
  return _parseAmount(amount).toStringAsFixed(2);
}

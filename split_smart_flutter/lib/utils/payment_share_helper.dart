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

/// Formats a WhatsApp-ready share URL containing a settlement summary.
///
/// [simplifiedDebts] should contain maps with keys `from` (String),
/// `to` (String), and `amount` (num), such as the output of
/// `SplitCalculator.simplifyDebts`.
///
/// Returns a `https://wa.me/?text=...` URL with an emoji-formatted summary
/// that can be opened with a URL launcher.
String formatWhatsAppSummary(
  String groupName,
  List<Map<String, dynamic>> simplifiedDebts,
) {
  final buffer = StringBuffer();
  buffer.writeln('🧾 *$groupName* — Settlement Summary');
  buffer.writeln('--------------------------------');

  if (simplifiedDebts.isEmpty) {
    buffer.writeln('✅ All settled up! No pending payments.');
  } else {
    for (var i = 0; i < simplifiedDebts.length; i++) {
      final debt = simplifiedDebts[i];
      final from = debt['from']?.toString() ?? 'Unknown';
      final to = debt['to']?.toString() ?? 'Unknown';
      final amount = _formatAmount(debt['amount']);
      buffer.writeln('${i + 1}. 💸 $from → $to: ₹$amount');
    }
    buffer.writeln('--------------------------------');
    buffer.writeln('📌 Total transactions: ${simplifiedDebts.length}');
  }

  buffer.write('\nShared via SplitSmart');

  final message = buffer.toString();
  return 'https://wa.me/?text=${Uri.encodeComponent(message)}';
}

String _formatAmount(dynamic amount) {
  if (amount is num) {
    if (amount == amount.roundToDouble()) {
      return amount.toStringAsFixed(2);
    }
    return amount.toStringAsFixed(2);
  }
  final parsed = double.tryParse(amount?.toString() ?? '');
  if (parsed == null) return '0.00';
  return parsed.toStringAsFixed(2);
}
